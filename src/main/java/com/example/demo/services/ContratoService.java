package com.example.demo.services;

import java.time.LocalDateTime;
import java.util.List;
import java.io.File;
import java.io.FileOutputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Objects;

import jakarta.mail.MessagingException;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import com.example.demo.models.ContratoModel;
import com.example.demo.models.ImovelModel;
import com.example.demo.models.OfertaModel;
import com.example.demo.repositories.ContratoRepository;
import com.example.demo.repositories.ImovelRepository;
import com.example.demo.repositories.OfertaRepository;
import com.lowagie.text.Document;
import com.lowagie.text.Font;
import com.lowagie.text.FontFactory;
import com.lowagie.text.Paragraph;
import com.lowagie.text.pdf.PdfWriter;

@Service
public class ContratoService {
    private final ContratoRepository repository;
    private final EmailService emailService;
    private final ImovelRepository imovelRepository;
    private final OfertaRepository ofertaRepository;
    private final Path uploadDirectory;

    public ContratoService(ContratoRepository repository, EmailService emailService,
            ImovelRepository imovelRepository, OfertaRepository ofertaRepository,
            @Value("${app.upload-dir:./uploads}") String uploadDir) {
        this.repository = repository;
        this.emailService = emailService;
        this.imovelRepository = imovelRepository;
        this.ofertaRepository = ofertaRepository;
        this.uploadDirectory = Paths.get(uploadDir, "contratos").toAbsolutePath().normalize();
    }

    public List<ContratoModel> findAll() {
        return repository.findAllByOrderByIdDesc();
    }

    public List<ContratoModel> findMine(String email) {
        return repository.findAllByOfertaUsuarioEmailOrderByIdDesc(email);
    }

    @Transactional
    public ContratoModel sign(Integer id, String email) {
        ContratoModel existing = repository.findByIdAndOfertaUsuarioEmail(id, email)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Contrato não encontrado"));
        Integer imovelId = existing.getOferta().getImovel().getId();
        ImovelModel imovel = imovelRepository.findByIdForUpdate(imovelId)
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Imóvel não encontrado"));
        List<OfertaModel> ofertasImovel = ofertaRepository.findAllByImovelIdForUpdate(imovelId);
        ContratoModel contrato = repository.findByIdForUpdate(id)
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Contrato não encontrado"));
        if (!"aguardando_assinatura".equals(normalizeStatus(contrato.getStatus()))) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Este contrato não aguarda assinatura");
        }
        String tipo = normalizeStatus(contrato.getOferta().getTipo());
        if (tipo.contains("alug")) {
            imovel.setStatus("alugado");
        } else if (tipo.contains("vend") || tipo.contains("compr")) {
            imovel.setStatus("vendido");
        } else {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Tipo da oferta inválido para concluir o contrato");
        }

        contrato.setStatus("assinado");
        contrato.setDataAssinatura(LocalDateTime.now());
        imovelRepository.save(imovel);
        ofertasImovel.stream()
            .filter(oferta -> !Objects.equals(oferta.getId(), contrato.getOferta().getId()))
            .filter(oferta -> !"recusada".equals(normalizeStatus(oferta.getStatus()))
                && !"cancelada".equals(normalizeStatus(oferta.getStatus())))
            .forEach(oferta -> oferta.setStatus("recusada"));
        ofertaRepository.saveAll(ofertasImovel);
        ContratoModel saved = repository.save(contrato);
        try {
            saved.setCaminhoPdf(generateSignedPdf(saved).toString());
            return repository.save(saved);
        } catch (Exception exception) {
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR,
                    "Não foi possível gerar o PDF do contrato assinado", exception);
        }
    }

    @Transactional
    public ContratoModel approve(Integer id) {
        ContratoModel contrato = requireAwaitingSignature(id);
        contrato.setDataAprovacao(LocalDateTime.now());
        return repository.save(contrato);
    }

    @Transactional
    public ContratoModel cancel(Integer id) {
        ContratoModel existing = repository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Contrato não encontrado"));
        Integer imovelId = existing.getOferta().getImovel().getId();
        ImovelModel imovel = imovelRepository.findByIdForUpdate(imovelId)
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Imóvel não encontrado"));
        List<OfertaModel> ofertasImovel = ofertaRepository.findAllByImovelIdForUpdate(imovelId);
        ContratoModel contrato = repository.findByIdForUpdate(id)
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Contrato não encontrado"));
        if ("cancelado".equals(normalizeStatus(contrato.getStatus()))) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "O contrato já está cancelado");
        }
        contrato.setStatus("cancelado");
        imovel.setStatus("disponivel");
        imovelRepository.save(imovel);
        ofertasImovel.stream()
            .filter(oferta -> Objects.equals(oferta.getId(), contrato.getOferta().getId()))
            .forEach(oferta -> oferta.setStatus("cancelada"));
        ofertasImovel.stream()
            .filter(oferta -> "em_espera".equals(normalizeStatus(oferta.getStatus())))
            .forEach(oferta -> oferta.setStatus("pendente"));
        ofertaRepository.saveAll(ofertasImovel);
        return repository.save(contrato);
    }

    public ContratoModel refuse(Integer id) {
        return cancel(id);
    }

    public ContratoModel markSent(Integer id) throws MessagingException {
        ContratoModel contrato = repository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Contrato não encontrado"));
        if (!"assinado".equals(normalizeStatus(contrato.getStatus()))) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Somente contratos assinados podem ser enviados");
        }
        File pdf;
        try {
            pdf = pdfFile(contrato);
        } catch (ResponseStatusException exception) {
            try {
                contrato.setCaminhoPdf(generateSignedPdf(contrato).toString());
                contrato = repository.save(contrato);
                pdf = pdfFile(contrato);
            } catch (Exception generationException) {
                throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR,
                        "Não foi possível preparar o PDF do contrato para envio", generationException);
            }
        }
        emailService.enviarEmailComAnexo(
                contrato.getOferta().getUsuario().getEmail(),
                "Contrato assinado #" + contrato.getId(),
                "Segue em anexo o contrato assinado.",
                pdf);
        return contrato;
    }

    public ContratoModel setPdfPath(Integer id, String path) {
        ContratoModel contrato = repository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Contrato não encontrado"));
        contrato.setCaminhoPdf(path);
        return repository.save(contrato);
    }

    private Path generateSignedPdf(ContratoModel contrato) throws Exception {
        Files.createDirectories(uploadDirectory);
        Path destination = uploadDirectory.resolve("contrato-" + contrato.getId() + "-assinado.pdf").normalize();
        if (!destination.startsWith(uploadDirectory)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Nome de arquivo inválido");
        }

        OfertaModel oferta = contrato.getOferta();
        ImovelModel imovel = oferta.getImovel();
        String modalidade = normalizeStatus(oferta.getTipo()).contains("alug") ? "LOCACAO" : "COMPRA E VENDA";
        String address = String.join(", ",
                java.util.stream.Stream.of(
                        imovel.getEndereco(),
                        imovel.getNumero(),
                        imovel.getComplemento(),
                        imovel.getBairro() == null ? null : imovel.getBairro().getNome(),
                        imovel.getCep())
                        .filter(value -> value != null && !value.isBlank())
                        .toList());

        Document document = new Document();
        PdfWriter.getInstance(document, new FileOutputStream(destination.toFile()));
        document.open();
        Font titleFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, "Cp1252", 16);
        Font headingFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, "Cp1252", 12);
        Font textFont = FontFactory.getFont(FontFactory.HELVETICA, "Cp1252", 11);

        document.add(new Paragraph("SCHNEIDER IMOVEIS", titleFont));
        document.add(new Paragraph("CONTRATO ASSINADO - " + modalidade, headingFont));
        document.add(new Paragraph("Contrato #" + contrato.getId() + " | Oferta #" + oferta.getId(), textFont));
        document.add(new Paragraph(" ", textFont));
        document.add(new Paragraph("1. PARTES", headingFont));
        document.add(new Paragraph("Cliente/proponente: " +
                safe(oferta.getUsuario().getNome()) + " (" + safe(oferta.getUsuario().getEmail()) + ")", textFont));
        document.add(new Paragraph("Imobiliaria: Schneider Imoveis", textFont));
        document.add(new Paragraph(" ", textFont));
        document.add(new Paragraph("2. IMOVEL", headingFont));
        document.add(new Paragraph("Identificacao: " + safe(imovel.getTitulo()), textFont));
        document.add(new Paragraph("Endereco: " + (address.isBlank() ? "Endereco a confirmar" : address), textFont));
        document.add(new Paragraph(" ", textFont));
        document.add(new Paragraph("3. CONDICOES", headingFont));
        document.add(new Paragraph("Modalidade: " + modalidade, textFont));
        document.add(new Paragraph("Valor proposto: R$ " +
                (oferta.getValorProposto() == null ? "0,00" : oferta.getValorProposto().toPlainString()), textFont));
        document.add(new Paragraph("Mensagem: " + safe(oferta.getMensagem()), textFont));
        document.add(new Paragraph(" ", textFont));
        document.add(new Paragraph("4. ASSINATURA ELETRONICA", headingFont));
        document.add(new Paragraph("Assinatura confirmada por " + safe(oferta.getUsuario().getNome()) +
                " em " + contrato.getDataAssinatura() + ".", textFont));
        document.add(new Paragraph("Documento gerado automaticamente pelo sistema Schneider Imoveis.", textFont));
        document.close();
        return destination;
    }

    private String safe(String value) {
        return value == null || value.isBlank() ? "Nao informado" : value.trim();
    }

    public File pdfFile(Integer id) {
        ContratoModel contrato = repository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Contrato não encontrado"));
        return pdfFile(contrato);
    }

    public File pdfFile(Integer id, String email) {
        ContratoModel contrato = email == null
                ? repository.findById(id).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Contrato não encontrado"))
                : repository.findByIdAndOfertaUsuarioEmail(id, email)
                        .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Contrato não encontrado"));
        return pdfFile(contrato);
    }

    private ContratoModel requireAwaitingSignature(Integer id) {
        ContratoModel contrato = repository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Contrato não encontrado"));
        if (!"aguardando_assinatura".equals(normalizeStatus(contrato.getStatus()))) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "O contrato não aguarda assinatura");
        }
        return contrato;
    }

    private File pdfFile(ContratoModel contrato) {
        if (contrato.getCaminhoPdf() == null || contrato.getCaminhoPdf().isBlank()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "PDF do contrato não disponível");
        }
        File file = new File(contrato.getCaminhoPdf()).getAbsoluteFile();
        if (!file.isFile()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Arquivo do contrato não encontrado");
        }
        return file;
    }

    private String normalizeStatus(String status) {
        return status == null ? "" : status.trim().toLowerCase().replace(' ', '_');
    }
}

package com.example.demo.services;

import java.io.File;
import java.util.Map;

import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;
import org.thymeleaf.TemplateEngine;
import org.thymeleaf.context.Context;

import com.example.demo.config.AppProperties;

import jakarta.mail.MessagingException;
import jakarta.mail.internet.MimeMessage;

@Service 
public class EmailService {

    private final JavaMailSender mailSender;
    private final TemplateEngine templateEngine;
    private final String remetente;

    public EmailService(JavaMailSender mailSender, TemplateEngine templateEngine,
            AppProperties appProperties) {
        this.mailSender = mailSender;
        this.templateEngine = templateEngine;
        this.remetente = appProperties.getMail().getFrom();
    }

    public void enviarEmailComTemplate(String para, String assunto,
                                  String template, Map<String, Object> variaveis)
            throws MessagingException {

        Context context = new Context();
        context.setVariables(variaveis);

        String html = templateEngine.process(template, context);

        MimeMessage mime = mailSender.createMimeMessage();
        MimeMessageHelper helper = new MimeMessageHelper(mime, true, "UTF-8");
        helper.setFrom(remetente);
        helper.setTo(para);
        helper.setSubject(assunto);
        helper.setText(html, true);

        mailSender.send(mime);
    }

    public void enviarEmailComAnexo(String para, String assunto, String texto, File anexo)
            throws MessagingException {
        if (remetente == null || remetente.isBlank()) {
            throw new IllegalStateException("O remetente de e-mail nao esta configurado.");
        }
        if (para == null || para.isBlank()) {
            throw new IllegalStateException("O cliente nao possui um e-mail cadastrado.");
        }
        if (anexo == null || !anexo.isFile()) {
            throw new IllegalStateException("O PDF do contrato nao esta disponivel.");
        }

        MimeMessage mime = mailSender.createMimeMessage();
        MimeMessageHelper helper = new MimeMessageHelper(mime, true, "UTF-8");
        helper.setFrom(remetente);
        helper.setTo(para);
        helper.setSubject(assunto);
        helper.setText(texto, false);
        helper.addAttachment(anexo.getName(), anexo);
        mailSender.send(mime);
    }
}
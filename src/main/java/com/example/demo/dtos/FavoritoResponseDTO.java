package com.example.demo.dtos;

import java.math.BigDecimal;
import java.util.List;

import com.example.demo.models.FavoritoModel;
import com.example.demo.models.ImovelModel;

public record FavoritoResponseDTO(Integer id, Integer imovelId, ImovelSummary imovel) {
    public static FavoritoResponseDTO from(FavoritoModel favorito) {
        ImovelModel imovel = favorito.getImovel();
        if (imovel == null) {
            return new FavoritoResponseDTO(favorito.getId(), null, null);
        }

        Neighborhood bairro = imovel.getBairro() == null
                ? null
                : new Neighborhood(imovel.getBairro().getNome(), imovel.getBairro().getCidade());
        PropertyType tipo = imovel.getTipoImovel() == null
                ? null
                : new PropertyType(imovel.getTipoImovel().getNome());
        List<Photo> fotos = imovel.getFotos() == null
                ? List.of()
                : imovel.getFotos().stream()
                        .map(foto -> foto.getId())
                        .map(Photo::new)
                        .toList();

        ImovelSummary summary = new ImovelSummary(
                imovel.getId(),
                imovel.getTitulo(),
                imovel.getFinalidade(),
                imovel.getStatus(),
                imovel.getPrecoVenda(),
                imovel.getPrecoAluguel(),
                bairro,
                tipo,
                imovel.getDormitorios(),
                imovel.getAreaTotal(),
                fotos);
        return new FavoritoResponseDTO(favorito.getId(), imovel.getId(), summary);
    }

    public record ImovelSummary(
            Integer id,
            String titulo,
            String finalidade,
            String status,
            BigDecimal precoVenda,
            BigDecimal precoAluguel,
            Neighborhood bairro,
            PropertyType tipoImovel,
            Integer dormitorios,
            BigDecimal areaTotal,
            List<Photo> fotos) {
    }

    public record Neighborhood(String nome, String cidade) {
    }

    public record PropertyType(String nome) {
    }

    public record Photo(Integer id) {
    }
}

package com.example.demo.services;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.Base64;
import java.util.Map;

import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import com.example.demo.config.AppProperties;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

import jakarta.mail.MessagingException;
import jakarta.mail.internet.MimeMessage;

@Service
public class GmailOAuthService {
    private static final URI TOKEN_ENDPOINT = URI.create("https://oauth2.googleapis.com/token");
    private static final URI SEND_ENDPOINT = URI.create(
            "https://gmail.googleapis.com/gmail/v1/users/me/messages/send");

    private final HttpClient httpClient;
    private final ObjectMapper objectMapper;
    private final String clientId;
    private final String clientSecret;
    private final String refreshToken;

    public GmailOAuthService(
            ObjectMapper objectMapper,
            AppProperties appProperties) {
        this.httpClient = HttpClient.newBuilder()
                .connectTimeout(Duration.ofSeconds(15))
                .build();
        this.objectMapper = objectMapper;
        AppProperties.Gmail.OAuth oauth = appProperties.getGmail().getOauth();
        this.clientId = oauth.getClientId();
        this.clientSecret = oauth.getClientSecret();
        this.refreshToken = oauth.getRefreshToken();
    }

    public void enviar(MimeMessage message) throws MessagingException {
        String accessToken = obterAccessToken();
        ByteArrayOutputStream output = new ByteArrayOutputStream();
        try {
            message.writeTo(output);
        } catch (IOException exception) {
            throw new IllegalStateException("Não foi possível preparar a mensagem para a Gmail API.", exception);
        }
        String rawMessage = Base64.getUrlEncoder().withoutPadding().encodeToString(output.toByteArray());

        try {
            String payload = objectMapper.writeValueAsString(Map.of("raw", rawMessage));
            HttpRequest request = HttpRequest.newBuilder(SEND_ENDPOINT)
                    .timeout(Duration.ofSeconds(30))
                    .header("Authorization", "Bearer " + accessToken)
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(payload))
                    .build();
            HttpResponse<String> response = httpClient.send(request,
                    HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            if (response.statusCode() < 200 || response.statusCode() >= 300) {
                throw new IllegalStateException(
                        "A Gmail API recusou o envio (HTTP " + response.statusCode()
                                + "). Verifique a autorização OAuth e a conta remetente.");
            }
        } catch (IOException exception) {
            throw new IllegalStateException("Não foi possível enviar a mensagem pela Gmail API.", exception);
        } catch (InterruptedException exception) {
            Thread.currentThread().interrupt();
            throw new IllegalStateException("O envio pela Gmail API foi interrompido.", exception);
        }
    }

    private String obterAccessToken() {
        if (!StringUtils.hasText(clientId) || !StringUtils.hasText(clientSecret)
                || !StringUtils.hasText(refreshToken)) {
            throw new IllegalStateException(
                    "Configure GOOGLE_OAUTH_CLIENT_ID, GOOGLE_OAUTH_CLIENT_SECRET e "
                            + "GOOGLE_OAUTH_REFRESH_TOKEN para enviar e-mails.");
        }

        String form = "client_id=" + codificar(clientId)
                + "&client_secret=" + codificar(clientSecret)
                + "&refresh_token=" + codificar(refreshToken)
                + "&grant_type=refresh_token";
        HttpRequest request = HttpRequest.newBuilder(TOKEN_ENDPOINT)
                .timeout(Duration.ofSeconds(15))
                .header("Content-Type", "application/x-www-form-urlencoded")
                .POST(HttpRequest.BodyPublishers.ofString(form))
                .build();

        try {
            HttpResponse<String> response = httpClient.send(request,
                    HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            JsonNode payload = objectMapper.readTree(response.body());
            if (response.statusCode() < 200 || response.statusCode() >= 300) {
                throw new IllegalStateException(
                        "Não foi possível renovar o token OAuth do Gmail (HTTP "
                                + response.statusCode() + "). Verifique as credenciais e o refresh token.");
            }
            String accessToken = payload.path("access_token").asText();
            if (!StringUtils.hasText(accessToken)) {
                throw new IllegalStateException("A resposta OAuth do Google não continha um access token.");
            }
            return accessToken;
        } catch (IOException exception) {
            throw new IllegalStateException("Não foi possível obter um token OAuth do Google.", exception);
        } catch (InterruptedException exception) {
            Thread.currentThread().interrupt();
            throw new IllegalStateException("A renovação do token OAuth do Google foi interrompida.", exception);
        }
    }

    private static String codificar(String valor) {
        return URLEncoder.encode(valor, StandardCharsets.UTF_8);
    }
}

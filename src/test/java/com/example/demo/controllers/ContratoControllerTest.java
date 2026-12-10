package com.example.demo.controllers;

import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.example.demo.services.ContratoService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.mail.MailSendException;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

class ContratoControllerTest {
    private ContratoService contratoService;
    private MockMvc mockMvc;

    @BeforeEach
    void setUp() {
        contratoService = mock(ContratoService.class);
        ContratoController controller = new ContratoController(contratoService, "target/test-uploads");
        mockMvc = MockMvcBuilders.standaloneSetup(controller).build();
    }

    @Test
    void shouldReportMailServerFailuresAsBadGateway() throws Exception {
        when(contratoService.markSent(18)).thenThrow(new MailSendException("SMTP rejected the message"));

        mockMvc.perform(post("/contratos/18/enviar"))
                .andExpect(status().isBadGateway())
                .andExpect(jsonPath("$.message")
                        .value("O servidor de e-mail recusou o envio. Confira as configurações SMTP."));
    }
}

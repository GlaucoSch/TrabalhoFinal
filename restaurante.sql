-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Tempo de geração: 11/12/2026 às 02:17
-- Versão do servidor: 10.4.32-MariaDB
-- Versão do PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Banco de dados: `restaurante`
--

-- --------------------------------------------------------

--
-- Estrutura para tabela `bairros`
--

CREATE TABLE `bairros` (
  `id` int(11) NOT NULL,
  `cep_final` varchar(255) DEFAULT NULL,
  `cep_inicial` varchar(255) DEFAULT NULL,
  `cidade` varchar(255) DEFAULT NULL,
  `estado` varchar(255) DEFAULT NULL,
  `nome` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `bairros`
--

INSERT INTO `bairros` (`id`, `cep_final`, `cep_inicial`, `cidade`, `estado`, `nome`) VALUES
(3, '01099999', '01000000', 'São Paulo', 'SP', 'Centro'),
(4, '01099999', '01000000', 'Panambi', 'RS', 'Centro'),
(5, '98280000', '98280000', 'Panambi', 'RS', 'Zona Norte'),
(6, '98280000', '98280000', 'Panambi', 'RS', 'Italiana');

-- --------------------------------------------------------

--
-- Estrutura para tabela `contratos`
--

CREATE TABLE `contratos` (
  `id` int(11) NOT NULL,
  `caminho_pdf` varchar(500) DEFAULT NULL,
  `data_aprovacao` datetime(6) DEFAULT NULL,
  `data_assinatura` datetime(6) DEFAULT NULL,
  `status` varchar(40) NOT NULL,
  `oferta_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `contratos`
--

INSERT INTO `contratos` (`id`, `caminho_pdf`, `data_aprovacao`, `data_assinatura`, `status`, `oferta_id`) VALUES
(18, 'C:\\Users\\Glauco_PC\\Documents\\pw4\\demo\\uploads\\contratos\\contrato-18-assinado.pdf', '2026-11-17 21:55:54.000000', '2026-11-17 21:56:36.000000', 'assinado', 38),
(34, 'C:\\Users\\Glauco_PC\\Documents\\pw4\\demo\\uploads\\contratos\\contrato-34-9b42ec08-339b-4afe-8d8a-dcaa07ee6188.pdf', '2026-12-09 22:23:09.000000', '2026-12-09 22:24:48.000000', 'assinado', 79),
(53, 'C:\\Users\\Glauco_PC\\Documents\\pw4\\demo\\uploads\\contratos\\contrato-53-assinado.pdf', '2026-12-10 00:41:47.000000', '2026-12-10 00:42:25.000000', 'assinado', 128),
(57, 'C:\\Users\\Glauco_PC\\Documents\\pw4\\demo\\uploads\\contratos\\contrato-57-4f437ad6-e0c2-40fc-9aea-50e6184d89e7.pdf', '2026-12-10 21:55:25.000000', '2026-12-10 21:56:32.000000', 'assinado', 138),
(58, NULL, '2026-12-10 22:07:22.000000', NULL, 'aguardando_assinatura', 139);

-- --------------------------------------------------------

--
-- Estrutura para tabela `favoritos`
--

CREATE TABLE `favoritos` (
  `id` int(11) NOT NULL,
  `imovel_id` int(11) NOT NULL,
  `usuario_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `favoritos`
--

INSERT INTO `favoritos` (`id`, `imovel_id`, `usuario_id`) VALUES
(7, 7, 53),
(9, 8, 53),
(8, 10, 53),
(13, 8, 160);

-- --------------------------------------------------------

--
-- Estrutura para tabela `fotos_imoveis`
--

CREATE TABLE `fotos_imoveis` (
  `id` int(11) NOT NULL,
  `caminho` varchar(255) DEFAULT NULL,
  `capa` bit(1) DEFAULT NULL,
  `nome_arquivo` varchar(255) DEFAULT NULL,
  `ordem` int(11) DEFAULT NULL,
  `imovel_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `fotos_imoveis`
--

INSERT INTO `fotos_imoveis` (`id`, `caminho`, `capa`, `nome_arquivo`, `ordem`, `imovel_id`) VALUES
(1, 'uploads\\3\\7b7efaee-1b08-41c1-93ab-a4322f132f8b_Captura de tela 2026-11-22 204229.png', b'0', '7b7efaee-1b08-41c1-93ab-a4322f132f8b_Captura de tela 2026-11-22 204229.png', 0, 3),
(2, '.\\uploads\\3\\1827d175-bdac-4166-9e20-88b77961ce19_Captura de tela 2024-06-23 204647.png', b'1', '1827d175-bdac-4166-9e20-88b77961ce19_Captura de tela 2024-06-23 204647.png', NULL, 3),
(3, 'uploads\\4\\9c7b52b7-eac2-40ac-8c6d-fb5c119e1423_Captura de tela 2026-11-22 204002.png', b'1', '9c7b52b7-eac2-40ac-8c6d-fb5c119e1423_Captura de tela 2026-11-22 204002.png', 1, 4),
(4, 'uploads\\7\\e8b1037d-37f8-44c0-b10c-5293fc6fcf54_Captura de tela 2026-11-22 204229.png', b'1', 'e8b1037d-37f8-44c0-b10c-5293fc6fcf54_Captura de tela 2026-11-22 204229.png', 0, 7),
(5, 'uploads\\7\\ed00823d-c21d-4b5a-babb-ad1d3ecb0c77_cincometros.png', b'0', 'ed00823d-c21d-4b5a-babb-ad1d3ecb0c77_cincometros.png', 0, 7),
(6, 'uploads\\7\\c29a0c08-f2f7-46f5-a0bf-2bb3e3fbf087_Captura de tela 2024-06-23 204647.png', b'0', 'c29a0c08-f2f7-46f5-a0bf-2bb3e3fbf087_Captura de tela 2024-06-23 204647.png', 0, 7),
(7, 'uploads\\8\\2d3a1173-c2b6-4d03-a63c-04691c17f67c_Captura de tela 2024-06-16 200846.png', b'0', '2d3a1173-c2b6-4d03-a63c-04691c17f67c_Captura de tela 2024-06-16 200846.png', 0, 8),
(8, 'uploads\\82\\12558c13-d279-4118-a293-8bc437d38b67_Captura de tela 2025-10-12 101525.png', b'0', '12558c13-d279-4118-a293-8bc437d38b67_Captura de tela 2025-10-12 101525.png', 0, 82);

-- --------------------------------------------------------

--
-- Estrutura para tabela `imovel`
--

CREATE TABLE `imovel` (
  `id` int(11) NOT NULL,
  `area` decimal(10,2) DEFAULT NULL,
  `banheiros` int(11) DEFAULT NULL,
  `complemento` varchar(255) DEFAULT NULL,
  `descricao` text DEFAULT NULL,
  `endereco` varchar(255) DEFAULT NULL,
  `numero` varchar(255) DEFAULT NULL,
  `preco_aluguel` decimal(15,2) DEFAULT NULL,
  `quartos` int(11) DEFAULT NULL,
  `titulo` varchar(255) DEFAULT NULL,
  `vagas_garagem` int(11) DEFAULT NULL,
  `bairro_id` int(11) DEFAULT NULL,
  `tipo_imovel_id` int(11) DEFAULT NULL,
  `area_construida` decimal(10,2) DEFAULT NULL,
  `area_total` decimal(10,2) DEFAULT NULL,
  `caracteristicas` text DEFAULT NULL,
  `cep` varchar(255) DEFAULT NULL,
  `destaque` bit(1) DEFAULT NULL,
  `dormitorios` int(11) DEFAULT NULL,
  `finalidade` varchar(255) DEFAULT NULL,
  `garagem` int(11) DEFAULT NULL,
  `preco_venda` decimal(15,2) DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `imovel`
--

INSERT INTO `imovel` (`id`, `area`, `banheiros`, `complemento`, `descricao`, `endereco`, `numero`, `preco_aluguel`, `quartos`, `titulo`, `vagas_garagem`, `bairro_id`, `tipo_imovel_id`, `area_construida`, `area_total`, `caracteristicas`, `cep`, `destaque`, `dormitorios`, `finalidade`, `garagem`, `preco_venda`, `status`) VALUES
(3, NULL, 2, 'Casa 02', 'Excelente casa em bairro tranquilo, próximo a escolas e comércios.', 'Rua das Flores', '123', 3500.00, NULL, 'Casa ampla com piscina', NULL, 5, 1, 180.75, 300.50, 'Piscina, Churrasqueira, Jardim', '12345-678', b'1', 3, 'aluguel', 2, 850000.00, 'alugado'),
(4, NULL, 2, NULL, 'Imóvel demonstrativo para testes da vitrine e dos filtros.', 'Rua de Teste', '101', NULL, NULL, 'Imóvel de teste Morada 01', NULL, 4, 1, 55.00, 63.00, 'Cadastro de teste 1', '98280000', b'0', 2, 'venda', 1, 260000.00, 'vendido'),
(5, NULL, 3, NULL, 'Imóvel demonstrativo para testes da vitrine e dos filtros.', 'Rua de Teste', '102', 1400.00, NULL, 'Imóvel de teste Morada 02', NULL, 4, 2, 62.00, 71.00, 'Cadastro de teste 2', '98280000', b'1', 3, 'aluguel', 2, NULL, 'alugado'),
(6, NULL, 1, NULL, 'Imóvel demonstrativo para testes da vitrine e dos filtros.', 'Rua de Teste', '103', 1500.00, NULL, 'Imóvel de teste Morada 03', NULL, 4, 1, 69.00, 79.00, 'Cadastro de teste 3', '98280000', b'0', 4, 'ambos', 0, 280000.00, 'alugado'),
(7, NULL, 2, '', 'Imóvel demonstrativo para testes da vitrine e dos filtros.', 'Rua de Teste', '104', NULL, NULL, 'Imóvel de teste Morada 04', NULL, 5, 2, 76.00, 87.00, 'Cadastro de teste 4', '98280000', b'1', 1, 'venda', 1, 290000.00, 'vendido'),
(8, NULL, 3, '', 'Imóvel demonstrativo para testes da vitrine e dos filtros.', 'Rua de Teste', '105', 1700.00, NULL, 'Imóvel de teste Morada 05', NULL, 6, 1, 83.00, 95.00, 'Cadastro de teste 5', '98280000', b'0', 2, 'aluguel', 2, NULL, 'reservado'),
(9, NULL, 1, NULL, 'Imóvel demonstrativo para testes da vitrine e dos filtros.', 'Rua de Teste', '106', 1800.00, NULL, 'Imóvel de teste Morada 06', NULL, 4, 2, 90.00, 103.00, 'Cadastro de teste 6', '98280000', b'1', 3, 'ambos', 0, 310000.00, 'alugado'),
(10, NULL, 2, NULL, 'Imóvel demonstrativo para testes da vitrine e dos filtros.', 'Rua de Teste', '107', NULL, NULL, 'Imóvel de teste Morada 07', NULL, 4, 1, 97.00, 111.00, 'Cadastro de teste 7', '98280000', b'0', 4, 'venda', 1, 320000.00, 'vendido'),
(11, NULL, 3, NULL, 'Imóvel demonstrativo para testes da vitrine e dos filtros.', 'Rua de Teste', '108', 2000.00, NULL, 'Imóvel de teste Morada 08', NULL, 4, 2, 104.00, 119.00, 'Cadastro de teste 8', '98280000', b'1', 1, 'aluguel', 2, NULL, 'disponivel'),
(12, NULL, 1, NULL, 'Imóvel demonstrativo para testes da vitrine e dos filtros.', 'Rua de Teste', '109', 2100.00, NULL, 'Imóvel de teste Morada 09', NULL, 4, 1, 111.00, 127.00, 'Cadastro de teste 9', '98280000', b'0', 2, 'ambos', 0, 340000.00, 'disponivel'),
(13, NULL, 2, NULL, 'Imóvel demonstrativo para testes da vitrine e dos filtros.', 'Rua de Teste', '110', NULL, NULL, 'Imóvel de teste Morada 10', NULL, 4, 2, 118.00, 135.00, 'Cadastro de teste 10', '98280000', b'1', 3, 'venda', 1, 350000.00, 'disponivel'),
(82, NULL, NULL, '', '', '', '', NULL, NULL, 'Predio comercial', NULL, 6, 3, NULL, NULL, '', '', b'0', NULL, 'venda', NULL, 3500.00, 'disponivel');

-- --------------------------------------------------------

--
-- Estrutura para tabela `ofertas`
--

CREATE TABLE `ofertas` (
  `id` int(11) NOT NULL,
  `data_criacao` datetime(6) NOT NULL,
  `mensagem` text DEFAULT NULL,
  `status` varchar(30) NOT NULL,
  `tipo` varchar(20) NOT NULL,
  `valor_proposto` decimal(15,2) NOT NULL,
  `imovel_id` int(11) NOT NULL,
  `usuario_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `ofertas`
--

INSERT INTO `ofertas` (`id`, `data_criacao`, `mensagem`, `status`, `tipo`, `valor_proposto`, `imovel_id`, `usuario_id`) VALUES
(38, '2026-11-17 21:55:38.000000', '', 'aceita', 'venda', 24235.00, 4, 53),
(79, '2026-12-09 22:22:37.000000', '', 'aceita', 'aluguel', 1300.00, 5, 53),
(128, '2026-12-10 00:38:49.000000', '', 'aceita', 'venda', 34500.00, 10, 160),
(129, '2026-12-10 00:40:05.000000', '', 'recusada', 'venda', 310000.00, 10, 53),
(138, '2026-12-10 21:53:17.000000', '', 'aceita', 'venda', 270000.00, 7, 171),
(139, '2026-12-10 22:05:55.000000', '', 'aceita', 'aluguel', 1600.00, 8, 160),
(140, '2026-12-10 22:06:30.000000', '', 'em_espera', 'aluguel', 1500.00, 8, 171);

-- --------------------------------------------------------

--
-- Estrutura para tabela `tipos_imoveis`
--

CREATE TABLE `tipos_imoveis` (
  `id` int(11) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `descricao` varchar(255) DEFAULT NULL,
  `nome` varchar(255) DEFAULT NULL,
  `updated_at` datetime(6) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tipos_imoveis`
--

INSERT INTO `tipos_imoveis` (`id`, `created_at`, `descricao`, `nome`, `updated_at`) VALUES
(1, '2026-09-22 20:12:27.000000', 'Imóvel residencial em condomínio', 'Apartamento', '2026-09-22 20:12:27.000000'),
(2, '2026-09-22 20:13:05.000000', 'Imóvel residencial em condomínio', 'Casa', '2026-09-22 20:13:05.000000'),
(3, '2026-09-29 21:17:53.000000', 'Excelente casa em bairro tranquilo, próximo a escolas e comércios.', 'Predio comercial', '2026-12-09 23:51:45.000000'),
(4, '2026-12-10 22:11:56.000000', 'eqwfqwrf', 'pavilhão', '2026-12-10 22:11:56.000000');

-- --------------------------------------------------------

--
-- Estrutura para tabela `usuários`
--

CREATE TABLE `usuários` (
  `id` int(11) NOT NULL,
  `email` varchar(255) DEFAULT NULL,
  `nome` varchar(255) DEFAULT NULL,
  `senha` varchar(255) DEFAULT NULL,
  `tipo` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `usuários`
--

INSERT INTO `usuários` (`id`, `email`, `nome`, `senha`, `tipo`) VALUES
(8, 'glauco.2022005150@aluno.iffar.edu.br', 'GLAUCO SCHNEIDER', '$2a$10$kQo9Zn0jVuNtSoCt8CYD2.19bLfuh3041LW/MhGGDhwW9ET6ZNpnq', 'ADMIN'),
(53, 'glaucoschneider@yahoo.com.br', 'GLAUCO ', '$2a$10$KY.Ce5Ic6HDAp8K.ZXbd3.zDgFfTKFaoQGHxL0aBJWT1PMqHZq6ba', 'USER'),
(160, 'teste@teste.com', 'Teste', '$2a$10$3T1ExTxOmwb1tE2GbCje5uoPpi6Ahav2A77popTWq.p3z24U9Y39W', 'USER'),
(171, 'teste2@teste.com', 'Teste2', '$2a$10$7oF27RLEZo.6m7Fy3GUmce/mIdija.JXVTxSt5gkFtkaLn0/Oxp1G', 'USER'),
(172, 'teste3@teste.com', 'teste3', '$2a$10$MVJr/Qn/KD9kyvpCX6abweedNGJcuI1seTCJKRCzRj/XrJHfm3GBS', 'ADMIN');

--
-- Índices para tabelas despejadas
--

--
-- Índices de tabela `bairros`
--
ALTER TABLE `bairros`
  ADD PRIMARY KEY (`id`);

--
-- Índices de tabela `contratos`
--
ALTER TABLE `contratos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `UK90snmgaot1ywcdr0j67i601e9` (`oferta_id`);

--
-- Índices de tabela `favoritos`
--
ALTER TABLE `favoritos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_favorito_usuario_imovel` (`usuario_id`,`imovel_id`),
  ADD KEY `FKar09jpoadvsin7oxf0xg6ppi0` (`imovel_id`);

--
-- Índices de tabela `fotos_imoveis`
--
ALTER TABLE `fotos_imoveis`
  ADD PRIMARY KEY (`id`),
  ADD KEY `FK43reccgr57welw05kst9hbl5j` (`imovel_id`);

--
-- Índices de tabela `imovel`
--
ALTER TABLE `imovel`
  ADD PRIMARY KEY (`id`),
  ADD KEY `FK755ou89fmdigoyhobcocqb81i` (`bairro_id`),
  ADD KEY `FKkflajyafc1kqbqivw6jwoy93k` (`tipo_imovel_id`);

--
-- Índices de tabela `ofertas`
--
ALTER TABLE `ofertas`
  ADD PRIMARY KEY (`id`),
  ADD KEY `FK7cm20uo92uylfsbjdyric2vko` (`imovel_id`),
  ADD KEY `FKjftwsmvkmnjmsnrons2hkvhs9` (`usuario_id`);

--
-- Índices de tabela `tipos_imoveis`
--
ALTER TABLE `tipos_imoveis`
  ADD PRIMARY KEY (`id`);

--
-- Índices de tabela `usuários`
--
ALTER TABLE `usuários`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT para tabelas despejadas
--

--
-- AUTO_INCREMENT de tabela `bairros`
--
ALTER TABLE `bairros`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de tabela `contratos`
--
ALTER TABLE `contratos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=59;

--
-- AUTO_INCREMENT de tabela `favoritos`
--
ALTER TABLE `favoritos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT de tabela `fotos_imoveis`
--
ALTER TABLE `fotos_imoveis`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT de tabela `imovel`
--
ALTER TABLE `imovel`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=83;

--
-- AUTO_INCREMENT de tabela `ofertas`
--
ALTER TABLE `ofertas`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=141;

--
-- AUTO_INCREMENT de tabela `tipos_imoveis`
--
ALTER TABLE `tipos_imoveis`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de tabela `usuários`
--
ALTER TABLE `usuários`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=173;

--
-- Restrições para tabelas despejadas
--

--
-- Restrições para tabelas `contratos`
--
ALTER TABLE `contratos`
  ADD CONSTRAINT `FKiaeme61hk3iji24m00oy8nwwk` FOREIGN KEY (`oferta_id`) REFERENCES `ofertas` (`id`);

--
-- Restrições para tabelas `favoritos`
--
ALTER TABLE `favoritos`
  ADD CONSTRAINT `FKar09jpoadvsin7oxf0xg6ppi0` FOREIGN KEY (`imovel_id`) REFERENCES `imovel` (`id`),
  ADD CONSTRAINT `FKef8iyb6vgoocut9lhcy3nityk` FOREIGN KEY (`usuario_id`) REFERENCES `usuários` (`id`);

--
-- Restrições para tabelas `fotos_imoveis`
--
ALTER TABLE `fotos_imoveis`
  ADD CONSTRAINT `FK43reccgr57welw05kst9hbl5j` FOREIGN KEY (`imovel_id`) REFERENCES `imovel` (`id`);

--
-- Restrições para tabelas `imovel`
--
ALTER TABLE `imovel`
  ADD CONSTRAINT `FK755ou89fmdigoyhobcocqb81i` FOREIGN KEY (`bairro_id`) REFERENCES `bairros` (`id`),
  ADD CONSTRAINT `FKkflajyafc1kqbqivw6jwoy93k` FOREIGN KEY (`tipo_imovel_id`) REFERENCES `tipos_imoveis` (`id`);

--
-- Restrições para tabelas `ofertas`
--
ALTER TABLE `ofertas`
  ADD CONSTRAINT `FK7cm20uo92uylfsbjdyric2vko` FOREIGN KEY (`imovel_id`) REFERENCES `imovel` (`id`),
  ADD CONSTRAINT `FKjftwsmvkmnjmsnrons2hkvhs9` FOREIGN KEY (`usuario_id`) REFERENCES `usuários` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

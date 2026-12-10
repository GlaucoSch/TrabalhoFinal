# TrabalhoFinal
# TrabalhoFinal
# TrabalhoFinal
# Trabalho_Final
# TrabalhoFinal

## E-mail pelo Gmail com OAuth 2.0

O envio usa a Gmail API e renova o access token usando um refresh token. Não é necessário usar senha de app.

1. No [Google Cloud Console](https://console.cloud.google.com/), crie ou selecione um projeto e habilite a **Gmail API**.
2. Configure a tela de consentimento OAuth e adicione a conta Gmail remetente como usuário de teste, se o app estiver no modo de teste.
3. Crie um ID do cliente OAuth do tipo **Aplicativo da Web**. Adicione `https://developers.google.com/oauthplayground` como URI de redirecionamento autorizado.
4. Abra o [OAuth 2.0 Playground](https://developers.google.com/oauthplayground), clique na engrenagem, habilite **Use your own OAuth credentials** e informe o ID e o segredo do cliente OAuth.
5. No campo de escopo, informe `https://www.googleapis.com/auth/gmail.send`, autorize a conta remetente e troque o código de autorização por tokens. Copie o **refresh token**.
6. Configure as variáveis abaixo no PowerShell antes de iniciar a aplicação:

```powershell
$env:MAIL_USERNAME="sua-conta@gmail.com"
$env:GOOGLE_OAUTH_CLIENT_ID="seu-client-id"
$env:GOOGLE_OAUTH_CLIENT_SECRET="seu-client-secret"
$env:GOOGLE_OAUTH_REFRESH_TOKEN="seu-refresh-token"
.\mvnw.cmd spring-boot:run
```

Mantenha os valores em segredo e não os registre em arquivos versionados. O `MAIL_USERNAME` deve ser a mesma conta que autorizou o escopo. Enquanto o app OAuth estiver em modo de teste, o refresh token pode expirar após sete dias; para uso contínuo, publique o app ou escolha uma configuração apropriada no Google Cloud.

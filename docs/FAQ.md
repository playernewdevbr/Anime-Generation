# Perguntas frequentes

## Existe uma Release para download?

Confira a área de [Releases](https://github.com/playernewdevbr/Anime-Generation/releases). Builds em Actions são temporários e não equivalem a uma Release oficial.

## Onde devo baixar o aplicativo?

Somente por uma Release publicada neste repositório. Não instale APKs ou executáveis obtidos de terceiros.

## Como funcionam as contas?

Cadastro, login e recuperação de senha usam o Supabase Auth. O backend precisa estar configurado e o provedor de e-mail habilitado.

## Meus dados sincronizam?

Sim, quando o app está conectado ao backend Supabase configurado. O catálogo, perfil, favoritos, Tier Lists, comentários e curtidas são armazenados no banco. Títulos, perfis e comentários são visíveis a usuários autenticados; cada conta só pode editar os próprios títulos e perfil.

## O app tem episódios, capítulos ou streaming?

Não. Essas funções ainda não estão implementadas, e o projeto não distribui conteúdo protegido.

## Posso instalar um APK encontrado em outro site?

Não é recomendado. Use apenas arquivos associados a uma Release publicada nesta página oficial.

## Como acompanho atualizações?

Abra o repositório no GitHub e use **Watch > Custom > Releases**.

## Como reporto um problema?

Use o template de bug disponível em `.github/ISSUE_TEMPLATE/bug-report.yml`. Inclua versão, dispositivo, versão do Android e passos para reproduzir.

## Como contribuo?

Leia [CONTRIBUTING.md](../CONTRIBUTING.md). O aplicativo usa Flutter; execute `flutter test` antes de enviar mudanças.

## Como reporto uma vulnerabilidade?

Siga as orientações privadas descritas em [SECURITY.md](../SECURITY.md). Não publique credenciais ou dados sensíveis em Issues públicas.

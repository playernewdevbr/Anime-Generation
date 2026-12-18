# Contribuindo

Obrigado pelo interesse em contribuir com o **Anime Generation**.

## Antes de começar

O aplicativo usa Flutter e Supabase. Antes de começar:

1. Procure uma Issue existente antes de abrir outra.
2. Explique claramente o problema ou a melhoria proposta.
3. Configure Flutter stable para executar e testar o aplicativo.
4. Configure um projeto Supabase de desenvolvimento conforme [docs/SUPABASE.md](docs/SUPABASE.md).
5. Não inclua credenciais, dados pessoais ou informações privadas.
6. Não envie arquivos APK, executáveis ou keystores.

## Tipos de contribuição

### Reportar bugs

Use o template de relatório de bug e informe:

- Versão do aplicativo
- Modelo e fabricante do dispositivo
- Versão do Android
- Passos para reproduzir
- Resultado esperado e resultado observado
- Capturas ou logs, removendo dados sensíveis

### Solicitar melhorias

Use o template de solicitação de recurso e descreva:

- Objetivo da ideia
- Caso de uso
- Comportamento esperado
- Alternativas consideradas

### Documentação

Correções de texto, links e organização podem ser propostas por Pull Request. Preserve o tom claro e técnico.

## Validar mudanças no app

Execute `flutter pub get` e `flutter test`. Mudanças no esquema do backend devem incluir uma migration SQL com políticas RLS; não desative RLS para facilitar testes.

## Pull Requests

1. Faça um fork do repositório.
2. Crie uma branch descritiva.
3. Realize mudanças pequenas e relacionadas.
4. Revise os arquivos alterados.
5. Abra o Pull Request usando o template do projeto.
6. Aguarde a análise dos mantenedores.

## Conduta

Mantenha o ambiente respeitoso, objetivo e profissional. Ataques pessoais, assédio ou compartilhamento de dados privados não serão tolerados.

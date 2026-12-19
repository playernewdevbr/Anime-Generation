# Anime Generation

<p align="center">
  <img src="assets/logo/anime-generation-logo.svg" alt="Anime Generation" width="220">
</p>

<p align="center">
  Um aplicativo Android para organizar e compartilhar seu interesse por animes e mangás.
</p>

<p align="center">
  <a href="https://github.com/playernewdevbr/Anime-Generation/releases"><img alt="Versão" src="https://img.shields.io/badge/vers%C3%A3o-0.2.0%20em%20desenvolvimento-6b7280"></a>
  <img alt="Plataforma atual" src="https://img.shields.io/badge/plataforma-Android-2563eb">
  <a href="LICENSE"><img alt="Licença MIT" src="https://img.shields.io/badge/licen%C3%A7a-MIT-black"></a>
</p>

## Sobre o aplicativo

Anime Generation é um projeto em desenvolvimento para fãs de animes e mangás. A primeira plataforma é Android. O aplicativo conecta-se a um projeto Supabase configurado para oferecer contas e sincronizar os dados da comunidade.

O catálogo é mantido pelos usuários: não há streaming de episódios, leitura de capítulos nem catálogo externo integrado.

## Funcionalidades

| Recurso | Estado |
| --- | --- |
| Cadastro, login e sessão | Implementados com Supabase Auth |
| Recuperação de senha | Envio pelo Supabase; depende da configuração de e-mail |
| Catálogos de animes e mangás | Catálogo comunitário, com inclusão manual e busca |
| Lista pessoal e favoritos | Sincronizados por conta |
| Tier List | Classificações pessoais S, A, B, C e D |
| Perfil | Nome de exibição editável |
| Comentários e curtidas | Compartilhados entre usuários autenticados |
| Episódios e capítulos | Ainda não implementados |

## Imagens

As capturas reais das telas serão adicionadas quando os builds Android puderem ser executados e verificados. A imagem abaixo é apenas um espaço reservado, não uma captura do aplicativo.

<p align="center">
  <img src="assets/screenshots/preview-placeholder.svg" alt="Espaço reservado para capturas reais do Anime Generation" width="240">
</p>

## Edições Android

- **Universal:** destinada à maior variedade de aparelhos Android compatíveis.
- **ARM64:** destinada a aparelhos com processador ARM de 64 bits; não significa que o aparelho precise ser potente.

As duas edições estão configuradas no workflow de compilação. **Ainda não há APK oficial publicado.** Quando disponíveis, os downloads serão anexados à página de [Releases](https://github.com/playernewdevbr/Anime-Generation/releases). Artefatos de validação do GitHub Actions não são versões oficiais.

## Tecnologias

- Flutter e Dart para o aplicativo Android.
- Supabase Flutter, Supabase Auth e Postgres para autenticação e dados.
- GitHub Actions para testes e builds Android.

## Instalação e configuração

Ainda não há instalador público. Para executar o projeto localmente:

1. Instale Flutter stable, Android SDK e Java 17.
2. Crie um projeto no Supabase e execute [`supabase/migrations/202612180001_initial_schema.sql`](supabase/migrations/202612180001_initial_schema.sql).
3. Configure o provedor de e-mail do Supabase conforme o guia [`docs/SUPABASE.md`](docs/SUPABASE.md).
4. Gere o projeto Android e instale as dependências:

```bash
flutter create --project-name anime_generation --org com.animegeneration --platforms=android .
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=SUA_CHAVE_PUBLICA
```

Use somente a chave pública `anon`/`publishable` no aplicativo. Nunca inclua a chave `service_role` ou outra chave secreta em um build cliente.

## Estrutura do projeto

```text
.
├── assets/
│   ├── banners/
│   ├── logo/
│   └── screenshots/
├── docs/
├── lib/
│   ├── data/
│   ├── auth_gate.dart
│   └── main.dart
├── supabase/migrations/
├── test/
├── .github/workflows/build-app.yml
├── CHANGELOG.md
├── CONTRIBUTING.md
├── LICENSE
└── pubspec.yaml
```

`lib/` contém as telas, autenticação e acesso aos dados; `supabase/migrations/` define o esquema e as políticas do banco; `docs/` reúne instruções para usuários e contribuidores.

## Roadmap

**Implementado no código:** autenticação, perfil, catálogo comunitário, lista pessoal, favoritos, Tier List, comentários e curtidas.

**Próximas etapas:** validar cadastro e sincronização com um projeto Supabase configurado; testar os APKs em aparelhos Android; adicionar capturas reais; avaliar dados de catálogo de fontes autorizadas e planejar episódios e capítulos.

## Contribuir

Consulte [`CONTRIBUTING.md`](CONTRIBUTING.md) para acompanhar o projeto e propor alterações. Use os modelos de Issues para relatar problemas ou sugerir melhorias. Não publique senhas, tokens ou dados pessoais.

## Licença

O projeto está sob a licença [MIT](LICENSE).

# Anime Generation

<p align="center">
  <img src="assets/logo/anime-generation-logo.svg" alt="Anime Generation" width="220">
</p>

<p align="center">
  <strong>Um projeto de entretenimento para fãs de animes e mangás.</strong>
</p>

<p align="center">
  <a href="https://github.com/playernewdevbr/Anime-Generation/releases"><img alt="Versão" src="https://img.shields.io/badge/prot%C3%B3tipo-0.1.0-6b7280"></a>
  <a href="https://github.com/playernewdevbr/Anime-Generation/releases"><img alt="Plataformas" src="https://img.shields.io/badge/plataformas-Android%20%7C%20Windows-2563eb"></a>
  <a href="LICENSE"><img alt="Licença MIT" src="https://img.shields.io/badge/licen%C3%A7a-MIT-black"></a>
</p>

## Apresentação

O **Anime Generation** é um aplicativo de entretenimento voltado a pessoas que acompanham animes e mangás. O primeiro protótipo já está no repositório, com uma interface Flutter para organizar títulos e experimentar recursos sociais localmente.

O desenvolvimento está em andamento. O protótipo não é uma versão oficial: ainda não tem catálogo online, contas de usuário, sincronização ou dados persistentes.

## Sobre o projeto

O objetivo é criar um espaço para explorar títulos, acompanhar episódios e capítulos e interagir com outros fãs por meio de favoritos, perfis, comentários, curtidas e Tier Lists. Nesta primeira etapa, os títulos são inseridos manualmente e as interações são mantidas somente na memória durante a sessão.

O **Android é a plataforma inicial**. A mesma base Flutter também prepara uma edição para Windows. Ainda não há APK ou executável oficial publicado.

## Funcionalidades

| Recurso | Estado no protótipo |
| --- | --- |
| Catálogos de animes e mangás | Cadastro manual local; sem catálogo ou busca online |
| Episódios e capítulos | Planejado; ainda não implementado |
| Favoritos | Funcional durante a sessão |
| Tier List | Classificação local por título durante a sessão |
| Perfis de usuários | Nome de exibição local; sem conta ou autenticação |
| Comentários e curtidas | Interações locais não compartilhadas |
| Personalização de perfil | Edição local do nome de exibição |

## Edições

O fluxo de build está configurado em [build-app.yml](.github/workflows/build-app.yml). Ele produz artefatos de validação no GitHub Actions após um build bem-sucedido. Os artefatos de Actions não são Releases oficiais.

### Anime Generation Universal

APK Android planejado para reunir suporte a ARM, ARM64 e x86_64 em um pacote, visando a maior variedade possível de celulares. É a edição recomendada para a maioria dos usuários. A compatibilidade ainda precisa ser validada em dispositivos reais.

### Anime Generation ARM64

APK Android separado para dispositivos ARM de 64 bits. ARM64 identifica a arquitetura do processador e não significa que o aparelho precisa ser potente.

### Anime Generation PC (EXE)

Edição Windows x64 com interface adaptável a monitores, teclado e mouse. O build do Windows gera um pacote ZIP com o `.exe` e os arquivos necessários para execução; não há executável oficial publicado no momento.

## Tecnologias

| Tecnologia | Uso identificado |
| --- | --- |
| Flutter | Interface e base multiplataforma do aplicativo |
| Dart | Implementação do aplicativo |
| Markdown e SVG | Documentação e recursos visuais do repositório |

## Instalação e atualizações

Não há APK nem executável oficial disponível neste momento. Não instale arquivos de terceiros que aleguem ser versões do Anime Generation.

Downloads oficiais serão publicados em [Releases](https://github.com/playernewdevbr/Anime-Generation/releases). Para acompanhar novidades:

1. Acesse a página de [Releases](https://github.com/playernewdevbr/Anime-Generation/releases).
2. No GitHub, use **Watch** e configure notificações para Releases.
3. Consulte o [CHANGELOG](CHANGELOG.md) para o histórico de alterações.

Para executar e compilar a partir do código, instale Flutter stable e gere os diretórios nativos uma vez:

```bash
flutter create --project-name anime_generation --org com.animegeneration --platforms=android,windows .
flutter pub get
flutter test
```

Para criar os APKs Android, também é necessário configurar o Android SDK e o Java 17:

```bash
flutter build apk --release --target-platform android-arm,android-arm64,android-x64
flutter build apk --release --target-platform android-arm64
```

O build PC `.exe` deve ser compilado no Windows com o workload **Desktop development with C++** do Visual Studio:

```powershell
flutter build windows --release
```

O fluxo de GitHub Actions também executa testes e publica artefatos de build para download na execução correspondente.

## Estrutura do repositório

```text
.
├── .github/
│   ├── ISSUE_TEMPLATE/
│   │   ├── bug-report.yml
│   │   ├── config.yml
│   │   └── feature-request.yml
│   ├── workflows/
│   │   └── build-app.yml
│   └── PULL_REQUEST_TEMPLATE.md
├── assets/
│   ├── banners/
│   ├── logo/
│   └── screenshots/
├── docs/
│   ├── FAQ.md
│   ├── FUNCIONALIDADES.md
│   └── INSTALACAO.md
├── lib/
│   └── main.dart
├── test/
│   └── widget_test.dart
├── .gitignore
├── analysis_options.yaml
├── CHANGELOG.md
├── CONTRIBUTING.md
├── LICENSE
├── pubspec.yaml
├── README.md
└── SECURITY.md
```

`lib/` contém o protótipo Flutter, `test/` os testes de interface, e `pubspec.yaml` descreve o projeto e suas dependências do SDK Flutter. `assets/logo/` contém a identidade visual; `assets/screenshots/` está reservado para capturas futuras e `assets/banners/` para banners. `docs/` reúne informações de instalação, funcionalidades planejadas e perguntas frequentes.

## Roadmap

### Estado atual

- Protótipo Flutter multiplataforma com catálogos manuais, favoritos, Tier List e interações locais em memória.
- Testes básicos e fluxo de build Android Universal, ARM64 e Windows configurados.
- Sem persistência, contas, sincronização, catálogo online ou Releases publicados.

### Etapas planejadas

1. Validar os builds em dispositivos Android e computadores Windows.
2. Definir uma fonte de dados autorizada para os catálogos.
3. Projetar persistência local e recuperação dos dados entre sessões.
4. Avaliar contas, sincronização e recursos sociais conectados.
5. Implementar acompanhamento de episódios e capítulos.
6. Planejar suporte a outras plataformas.

As etapas são uma direção de trabalho e podem mudar conforme o desenvolvimento.

## Contribuição

Para acompanhar o projeto, observe as Releases e as Issues deste repositório. Sugestões e relatos podem ser enviados pelos templates disponíveis ao criar uma Issue.

Antes de propor alterações, leia [CONTRIBUTING.md](CONTRIBUTING.md). Execute `flutter test` antes de enviar mudanças na interface ou na lógica do aplicativo.

## Licença

O repositório contém o arquivo [LICENSE](LICENSE), que identifica a licença **MIT**. Consulte o arquivo para ver os termos aplicáveis.

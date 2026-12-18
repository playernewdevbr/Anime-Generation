# Anime Generation

<p align="center">
  <img src="assets/logo/anime-generation-logo.svg" alt="Anime Generation" width="220">
</p>

<p align="center">
  <strong>Um projeto de entretenimento para fãs de animes e mangás.</strong>
</p>

<p align="center">
  <a href="https://github.com/playernewdevbr/Anime-Generation/releases"><img alt="Versão" src="https://img.shields.io/badge/vers%C3%A3o-ainda%20n%C3%A3o%20publicada-6b7280"></a>
  <a href="https://github.com/playernewdevbr/Anime-Generation/releases"><img alt="Plataforma inicial" src="https://img.shields.io/badge/plataforma-inicial%3A%20Android-2563eb"></a>
  <a href="LICENSE"><img alt="Licença MIT" src="https://img.shields.io/badge/licen%C3%A7a-MIT-black"></a>
</p>

## Apresentação

O **Anime Generation** é um projeto de aplicativo de entretenimento voltado a pessoas que acompanham animes e mangás. A proposta reúne catálogos e recursos sociais em uma experiência organizada para descobrir, acompanhar e compartilhar interesses.

O desenvolvimento está em andamento. Os recursos descritos neste README são planejados e ainda não representam funcionalidades disponíveis no aplicativo.

## Sobre o projeto

O objetivo é criar um espaço para explorar títulos, acompanhar episódios e capítulos e interagir com outros fãs por meio de recursos como favoritos, perfis, comentários, curtidas e Tier Lists.

O **Android será a primeira plataforma**. A arquitetura e a experiência poderão ser expandidas para outras plataformas no futuro, conforme o projeto avançar. Este repositório ainda não contém o código-fonte do aplicativo nem uma versão instalável.

## Funcionalidades planejadas

Os itens abaixo são objetivos de desenvolvimento, não recursos implementados:

| Recurso | Proposta |
| --- | --- |
| Catálogo de animes | Explorar e consultar títulos de anime |
| Catálogo de mangás | Explorar e consultar títulos de mangá |
| Episódios e capítulos | Acompanhar conteúdo relacionado aos títulos |
| Favoritos | Salvar títulos de interesse |
| Tier List | Organizar títulos em listas classificadas pelo usuário |
| Perfis de usuários | Apresentar informações e atividade dos usuários |
| Comentários e curtidas | Interagir com publicações e conteúdos |
| Personalização de perfil | Ajustar a apresentação do perfil |

## Edições planejadas

As edições abaixo são planos de distribuição. Nenhuma delas está disponível para download atualmente.

### Anime Generation Universal

Edição Android planejada para atender à maior variedade possível de celulares, com atenção a aparelhos básicos e intermediários e a diferentes arquiteturas e configurações. Será a opção recomendada para a maioria dos usuários, após validação de compatibilidade.

### Anime Generation ARM64

Edição planejada para dispositivos Android com processadores ARM de 64 bits. ARM64 identifica a arquitetura do processador e não significa, por si só, que o aparelho precisa ser potente. A compatibilidade e os ganhos de otimização ainda serão avaliados.

### Anime Generation PC (EXE)

Possível edição futura para computadores, com interface planejada para monitores, teclado e mouse. O desenvolvimento para PC ainda não começou e não há executável disponível.

## Tecnologias

O repositório não contém código-fonte do aplicativo, portanto a linguagem, os frameworks e as tecnologias de implementação ainda não estão identificados.

Os arquivos atuais usam **Markdown** para documentação e **SVG** para recursos visuais. Esses formatos não indicam qual tecnologia será usada no aplicativo.

## Instalação e atualizações

Não há aplicativo ou APK oficial disponível neste momento. Não instale arquivos de terceiros que aleguem ser versões do Anime Generation.

Quando houver versões oficiais, os downloads e as respectivas notas serão publicados em [Releases](https://github.com/playernewdevbr/Anime-Generation/releases). Para acompanhar novidades:

1. Acesse a página de [Releases](https://github.com/playernewdevbr/Anime-Generation/releases).
2. No GitHub, use **Watch** e configure notificações para Releases.
3. Consulte o [CHANGELOG](CHANGELOG.md) para o histórico de alterações.

Os requisitos de sistema e as instruções de instalação serão informados junto às versões publicadas.

## Estrutura do repositório

```text
.
├── .github/
│   ├── ISSUE_TEMPLATE/
│   │   ├── bug-report.yml
│   │   ├── config.yml
│   │   └── feature-request.yml
│   └── PULL_REQUEST_TEMPLATE.md
├── assets/
│   ├── banners/
│   ├── logo/
│   └── screenshots/
├── docs/
│   ├── FAQ.md
│   ├── FUNCIONALIDADES.md
│   └── INSTALACAO.md
├── .gitignore
├── CHANGELOG.md
├── CONTRIBUTING.md
├── LICENSE
├── README.md
└── SECURITY.md
```

`assets/logo/` contém a identidade visual; `assets/screenshots/` está reservado para capturas futuras e `assets/banners/` para banners. `docs/` reúne informações de instalação, funcionalidades planejadas e perguntas frequentes. Os arquivos na raiz e em `.github/` orientam o histórico, a contribuição, a segurança e o uso dos templates do projeto.

## Roadmap

### Estado atual

- Repositório público criado com documentação, templates e recursos visuais.
- Aplicativo ainda em desenvolvimento; não há código-fonte, versão publicada ou funcionalidades implementadas neste repositório.

### Etapas planejadas

1. Definir os requisitos funcionais, a experiência e a base técnica do aplicativo.
2. Desenvolver a primeira experiência para Android e os catálogos de animes e mangás.
3. Avaliar o acompanhamento de episódios e capítulos e os recursos de interação social.
4. Implementar e testar favoritos, perfis, comentários, curtidas, personalização e Tier Lists.
5. Validar compatibilidade e preparar as edições Android Universal e ARM64.
6. Avaliar a expansão para outras plataformas, incluindo a possível edição PC (EXE).

As etapas são uma direção de trabalho e podem mudar conforme o desenvolvimento.

## Contribuição

Para acompanhar o projeto, observe as Releases e as Issues deste repositório. Sugestões e relatos podem ser enviados pelos templates disponíveis ao criar uma Issue.

Antes de propor alterações, leia [CONTRIBUTING.md](CONTRIBUTING.md). Como o código do aplicativo ainda não está neste repositório, as contribuições atualmente podem se concentrar em documentação e organização do projeto.

## Licença

O repositório contém o arquivo [LICENSE](LICENSE), que identifica a licença **MIT**. Consulte o arquivo para ver os termos aplicáveis.

# Anime Generation

<p align="center">
  <img src="assets/logo/anime-generation-logo.svg" alt="Anime Generation" width="220">
</p>

<p align="center">
  <strong>Seu espaço para descobrir, organizar e compartilhar animes e mangás.</strong>
</p>

<p align="center">
  <a href="https://github.com/playernewdevbr/Anime-Generation/releases"><img alt="Status da versão" src="https://img.shields.io/badge/vers%C3%A3o-0.2.0%20em%20prepara%C3%A7%C3%A3o-6b7280"></a>
  <a href="https://github.com/playernewdevbr/Anime-Generation/releases"><img alt="Plataformas" src="https://img.shields.io/badge/plataformas-Android%20%7C%20Windows-2563eb"></a>
  <a href="LICENSE"><img alt="Licença MIT" src="https://img.shields.io/badge/licen%C3%A7a-MIT-black"></a>
</p>

## Apresentação

O **Anime Generation** é um aplicativo de entretenimento para fãs de animes e mangás. Com um projeto Supabase configurado, permite criar uma conta, explorar um catálogo comunitário, organizar títulos e interagir com comentários.

O aplicativo está em desenvolvimento. Os APKs e o pacote Windows só serão anunciados como versões oficiais quando publicados em uma Release deste repositório.

## Sobre o projeto

O Android é a plataforma inicial. O projeto também prepara uma edição Windows para computadores; outras plataformas poderão ser avaliadas futuramente.

As contas e os dados são gerenciados pelo Supabase. Títulos adicionados aparecem no catálogo para usuários autenticados. Favoritos e classificações são privados por conta; comentários e curtidas são compartilhados entre as contas.

## Funcionalidades

| Recurso | Estado atual |
| --- | --- |
| Cadastro, login e sessão persistente | Integrado ao Supabase Auth |
| Recuperação de senha | Envio de e-mail pelo Supabase; o projeto precisa configurar o provedor de e-mail e URLs |
| Catálogos de animes e mangás | Catálogo comunitário com cadastro manual e busca por título |
| Favoritos | Salvos privadamente por conta para qualquer título do catálogo |
| Tier List | Classificação privada S, A, B, C e D por conta |
| Perfis | Nome de exibição editável e sincronizado |
| Comentários e curtidas | Compartilhados entre contas autenticadas |
| Episódios e capítulos | Ainda não implementado |
| Fonte externa de dados e imagens | Ainda não integrada |

O projeto não disponibiliza episódios, capítulos, streaming nem conteúdo protegido. O catálogo é composto pelos títulos adicionados pela comunidade.

## Edições

O mesmo código Flutter é preparado para três pacotes. Builds do GitHub Actions são artefatos temporários; não são Releases oficiais.

| Edição | Alvo | Detalhes |
| --- | --- | --- |
| Anime Generation Universal | Android | APK para ARM, ARM64 e x86_64; recomendado para a maioria dos dispositivos compatíveis |
| Anime Generation ARM64 | Android | APK dedicado a processadores ARM de 64 bits; isso não significa que o aparelho precisa ser potente |
| Anime Generation PC | Windows x64 | ZIP com o `.exe` e as bibliotecas necessárias; o executável não deve ser separado do pacote |

**Downloads oficiais:** ainda não há uma Release publicada. Quando disponíveis, os arquivos serão anexados à página de [Releases](https://github.com/playernewdevbr/Anime-Generation/releases).

## Tecnologias

| Tecnologia | Uso |
| --- | --- |
| Flutter | Interface e builds Android/Windows |
| Dart | Implementação do aplicativo |
| Supabase Flutter | Autenticação, sessão e acesso ao backend |
| Supabase Auth e Postgres | Contas e sincronização de dados com políticas RLS |
| GitHub Actions | Testes e builds de validação e Release |

## Configuração e execução

### Backend

Crie um projeto Supabase e execute a migration [`supabase/migrations/202612180001_initial_schema.sql`](supabase/migrations/202612180001_initial_schema.sql). Configure o provedor de e-mail para confirmar novas contas e enviar redefinições de senha. O guia completo está em [docs/SUPABASE.md](docs/SUPABASE.md).

### Executar localmente

Instale Flutter stable e configure Android SDK ou Windows Desktop, conforme a plataforma. Depois:

```bash
flutter create --project-name anime_generation --org com.animegeneration --platforms=android,windows .
flutter pub get
flutter test
flutter run \
  --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=SUA_CHAVE_PUBLICA
```

Use apenas a chave pública `anon`/`publishable` do Supabase no app. **Nunca** inclua a chave `service_role` ou outra chave secreta em um build cliente.

Instruções de instalação, build e download estão em [docs/INSTALACAO.md](docs/INSTALACAO.md).

## Releases e atualizações

Os pacotes para usuários serão publicados em [Releases](https://github.com/playernewdevbr/Anime-Generation/releases). Acompanhe o repositório com **Watch > Custom > Releases**. O workflow [Build applications](.github/workflows/build-app.yml) executa testes e prepara os três pacotes; tags de versão só publicam quando os builds terminam com sucesso e o APK está assinado com a chave de release configurada.

## Estrutura do repositório

```text
.
├── .github/
│   ├── ISSUE_TEMPLATE/
│   ├── workflows/build-app.yml
│   └── PULL_REQUEST_TEMPLATE.md
├── .gitignore
├── analysis_options.yaml
├── assets/
│   ├── banners/
│   ├── logo/
│   └── screenshots/
├── CHANGELOG.md
├── CONTRIBUTING.md
├── docs/
│   ├── FAQ.md
│   ├── FUNCIONALIDADES.md
│   ├── INSTALACAO.md
│   └── SUPABASE.md
├── lib/
│   ├── data/
│   │   ├── app_store.dart
│   │   └── models.dart
│   ├── auth_gate.dart
│   └── main.dart
├── pubspec.yaml
├── README.md
├── SECURITY.md
├── supabase/migrations/
│   └── 202612180001_initial_schema.sql
├── test/widget_test.dart
└── LICENSE
```

`lib/` contém a interface, autenticação e acesso aos dados; `supabase/migrations/` define tabelas, índices e políticas de acesso; `test/` contém testes de interface. `assets/` reúne identidade visual e espaços reservados para imagens.

## Roadmap

### Implementado no código

- Cadastro, login, sessão persistente e recuperação de senha.
- Perfis e catálogo comunitário com busca.
- Favoritos, Tier List, comentários, curtidas e exclusão das próprias entradas.
- Políticas RLS para separar operações autenticadas e limitar alterações ao proprietário.
- Fluxo de build Android Universal, ARM64 e Windows.

### Próximas etapas

1. Configurar e validar o projeto Supabase e os builds de Release.
2. Testar instalação, criação de conta, confirmação de e-mail e sincronização em dispositivos reais.
3. Adicionar acompanhamento de episódios e capítulos.
4. Avaliar uma fonte de metadados autorizada e imagens com licença adequada.
5. Melhorar moderação, acessibilidade e suporte a plataformas adicionais.

## Contribuição e suporte

Abra uma Issue usando os templates para reportar problemas ou sugerir melhorias. Para contribuir com código ou documentação, leia [CONTRIBUTING.md](CONTRIBUTING.md). Não publique senhas, tokens ou dados pessoais.

## Licença

Este repositório contém a licença [MIT](LICENSE). Consulte o arquivo para os termos completos.

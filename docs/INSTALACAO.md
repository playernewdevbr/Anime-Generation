# Execução, instalação e builds

## Downloads oficiais

Os APKs só são oficiais quando anexados a uma [Release](https://github.com/playernewdevbr/Anime-Generation/releases). Builds apresentados na página **Actions** são artefatos temporários para validação.

Até a publicação da primeira Release, não instale APKs obtidos de terceiros.

## Preparar o ambiente

Instale Flutter stable, Android SDK e Java 17.

Gere os diretórios nativos e instale as dependências:

```bash
flutter create --project-name anime_generation --org com.animegeneration --platforms=android .
flutter pub get
```

Configure um backend Supabase seguindo [SUPABASE.md](SUPABASE.md), depois rode os testes:

```bash
flutter test
```

## Executar localmente

Passe a URL e a chave pública `anon`/`publishable` do seu projeto:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=SUA_CHAVE_PUBLICA
```

Não use a chave secreta `service_role` em builds cliente.

## Builds Android

APK Universal, com suporte a ARM, ARM64 e x86_64:

```bash
flutter build apk --release \
  --target-platform android-arm,android-arm64,android-x64 \
  --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=SUA_CHAVE_PUBLICA
```

APK ARM64:

```bash
flutter build apk --release \
  --target-platform android-arm64 \
  --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=SUA_CHAVE_PUBLICA
```

Os arquivos resultantes ficam em `build/app/outputs/flutter-apk/`. APKs destinados a atualização devem usar sempre a mesma chave de assinatura de Release.

## GitHub Actions e publicação

O workflow [Build Android applications](../.github/workflows/build-app.yml) executa os testes e compila os APKs Universal e ARM64. Para builds funcionais, configure `SUPABASE_URL` e `SUPABASE_ANON_KEY` nos Secrets do repositório, e aplique a migration descrita em [SUPABASE.md](SUPABASE.md).

Uma tag `v*` publica uma pré-release após os builds passarem. Para essa publicação, configure também os quatro secrets de assinatura Android descritos no guia Supabase. Faça backup do keystore: sem a mesma chave, o Android não aceitará uma versão futura como atualização da instalada.

## Atualização e remoção

Para atualizar, baixe a versão mais recente da área de Releases e siga as instruções daquela versão. Para remover o app Android, abra **Configurações > Aplicativos > Anime Generation > Desinstalar**.

# Execução e builds

## Estado das versões

O repositório contém um protótipo Flutter, mas ainda não existe APK ou executável oficial. Os builds executados pelo GitHub Actions são artefatos de validação, não Releases oficiais. Baixe versões de usuário somente pela área de [Releases](https://github.com/playernewdevbr/Anime-Generation/releases).

## Executar localmente

Instale Flutter stable e, na raiz do repositório, gere os diretórios nativos do Android e Windows:

```bash
flutter create --project-name anime_generation --org com.animegeneration --platforms=android,windows .
flutter pub get
flutter test
```

Os dados do protótipo são mantidos somente na memória durante a sessão. Não há conta, sincronização ou catálogo online.

## Builds Android

Configure o Android SDK e o Java 17. Para criar o APK Universal com suporte a ARM, ARM64 e x86_64:

```bash
flutter build apk --release --target-platform android-arm,android-arm64,android-x64
```

Para criar o APK destinado a ARM64:

```bash
flutter build apk --release --target-platform android-arm64
```

Os arquivos resultantes ficam em `build/app/outputs/flutter-apk/`.

## Build para Windows

Em um computador Windows, instale Flutter stable e o workload **Desktop development with C++** do Visual Studio. Então execute:

```powershell
flutter build windows --release
```

O executável e suas dependências ficam em `build/windows/x64/runner/Release/`. Distribua o diretório completo ou um arquivo compactado dele; o `.exe` não deve ser separado dos arquivos necessários.

## Artefatos de CI

O workflow [Build applications](../.github/workflows/build-app.yml) compila os dois APKs e o pacote Windows e executa os testes. Os artefatos podem ser baixados na página **Actions** da execução bem-sucedida e têm validade limitada pelo GitHub. Eles não substituem uma Release oficial.

## Downloads e atualizações oficiais

Quando houver versões para usuários, os APKs e o pacote Windows serão anexados a uma Release em [Releases](https://github.com/playernewdevbr/Anime-Generation/releases). Confira as notas e requisitos informados na respectiva publicação. Não instale pacotes de fontes não verificadas.

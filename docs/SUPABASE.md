# Configuração do Supabase

O aplicativo usa Supabase Auth para cadastro e login e Postgres com Row Level Security (RLS) para sincronizar perfis, títulos, comentários e curtidas. O banco rejeita acesso não autenticado e restringe alterações a cada usuário.

## Criar o backend

1. Crie um projeto no [Supabase](https://supabase.com/dashboard).
2. No **SQL Editor**, execute `supabase/migrations/202612180001_initial_schema.sql`.
3. Em **Authentication > Providers**, habilite Email.
4. Configure a confirmação de e-mail e os limites de autenticação conforme a política do projeto.
5. Em **Project Settings > API**, copie a Project URL e a chave pública `anon`/`publishable`.

O gatilho da migration cria um perfil quando uma conta é registrada. Os títulos aparecem no catálogo comunitário para usuários autenticados; cada pessoa só pode apagar os próprios títulos. Uma tabela separada mantém a lista, os favoritos e a Tier List de cada pessoa privados. Comentários e curtidas ficam visíveis para contas autenticadas.

## Executar localmente

Nunca use a chave `service_role` ou outra chave secreta no aplicativo. A URL do projeto e a chave pública são identificadores destinados ao cliente; a segurança dos dados depende das políticas RLS da migration.

```bash
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=SUA_CHAVE_PUBLICA
```

Para fazer builds locais, use os mesmos `--dart-define` nos comandos `flutter build`.

## Configurar builds do GitHub Actions

No repositório, abra **Settings > Secrets and variables > Actions** e adicione:

- `SUPABASE_URL`: Project URL
- `SUPABASE_ANON_KEY`: chave pública `anon`/`publishable`

Esses valores são necessários para que os pacotes de CI conectem ao backend. Não adicione a chave `service_role` em nenhum build ou código cliente. Builds sem configuração do backend exibem uma tela de configuração e não oferecem cadastro ou sincronização.

Para publicar APKs de atualização com a mesma identidade, gere uma chave Android sua e guarde uma cópia segura fora do repositório:

```bash
keytool -genkeypair -v \
  -keystore anime-generation-release.jks \
  -storetype JKS \
  -alias anime-generation \
  -keyalg RSA \
  -keysize 3072 \
  -validity 10000
base64 -w 0 anime-generation-release.jks | gh secret set ANDROID_KEYSTORE_BASE64 --repo playernewdevbr/Anime-Generation
```

No prompt do `gh secret set`, configure `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD` e `ANDROID_KEY_ALIAS` (use o alias `anime-generation`). Mantenha uma cópia de segurança protegida do keystore e das senhas. Sem a chave original, atualizações Android futuras não poderão substituir a versão instalada.

Uma tag `v*` executa os testes e builds; se tudo passar, cria uma pré-release no GitHub com os APKs assinados e o pacote Windows. Não crie a tag enquanto os dois segredos Supabase e os quatro segredos de assinatura não estiverem configurados.

## E-mail e recuperação de senha

Configure o provedor de e-mail do projeto para envio de confirmações e recuperação. Para uso público, configure SMTP próprio em vez do serviço de teste com limites reduzidos.

Configure Site URL e Redirect URLs no painel Supabase de acordo com os domínios dos clientes publicados. Antes de ativar recuperação por deep link móvel, registre e valide o esquema de callback de cada plataforma.

## Privacidade e acesso

- Senhas e sessões são gerenciadas pelo Supabase Auth.
- A chave pública pode ser extraída do cliente; ela não substitui autenticação nem RLS.
- Títulos, nomes de exibição, comentários e curtidas ficam visíveis a usuários autenticados.
- Favoritos e classificações pessoais são isolados por usuário via RLS.
- Não desative RLS e não conceda acesso ao papel `anon` às tabelas de usuário.

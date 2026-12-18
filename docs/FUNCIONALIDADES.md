# Funcionalidades

## Disponíveis no código atual

- Cadastro e login com e-mail e senha via Supabase Auth.
- Recuperação de senha por e-mail, quando configurada no projeto.
- Sessão persistente e opção de sair.
- Catálogo comunitário de títulos adicionados manualmente.
- Pesquisa local no catálogo carregado.
- Lista pessoal, favoritos e Tier List privados para cada conta e título.
- Perfil com nome de exibição sincronizado.
- Comentários e curtidas compartilhados entre usuários autenticados.
- Exclusão dos próprios títulos; comentários associados são removidos pelo banco.
- Interface adaptável a celular e desktop.

As operações usam tabelas com Row Level Security. Cada conta só altera o próprio perfil, status pessoal dos títulos, títulos que publicou e curtidas; os itens do catálogo, nomes de exibição e comentários são visíveis aos usuários autenticados.

## Ainda não implementadas

- Catálogo de metadados mantido por uma API externa.
- Capas e imagens de animes e mangás.
- Acompanhamento de episódios e capítulos.
- Moderação e denúncia de conteúdo.
- Upload de avatar e mais opções de personalização.
- Notificações e suporte a plataformas além de Android e Windows.

O aplicativo não hospeda nem distribui episódios, capítulos ou streaming.

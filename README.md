# Robert Haus · Sistema de Gestão WebApp

Esta versão transforma o HTML original em um aplicativo web instalável, com:

- login por e-mail e senha;
- sincronização dos dados entre celular, tablet e computador;
- banco de dados protegido por usuário;
- anexos armazenados em bucket privado;
- atualização em tempo real entre dispositivos;
- cache local para funcionamento temporário sem internet;
- instalação como aplicativo (PWA);
- migração automática dos dados salvos pela versão antiga no navegador;
- backup e importação em JSON mantidos.

## Por que é necessário usar o Supabase

O GitHub Pages publica HTML, CSS e JavaScript, mas não funciona como banco de dados. O GitHub hospedará a interface; o Supabase armazenará os dados, usuários e anexos.

## 1. Criar o projeto no Supabase

1. Entre no Supabase e crie um projeto.
2. Aguarde o banco ficar disponível.
3. Abra **SQL Editor**.
4. Copie todo o conteúdo de `supabase-setup.sql`.
5. Execute o SQL.

Esse arquivo cria:

- a tabela `rh_user_data`;
- as políticas de segurança RLS;
- a atualização em tempo real;
- o bucket privado `project-files`;
- as políticas dos anexos.

## 2. Configurar a conexão

No painel do Supabase, procure as informações da API do projeto e copie:

- **Project URL**;
- **Publishable key** ou **anon public key**.

Edite `config.js`:

```js
window.RH_CONFIG = {
  supabaseUrl: 'https://xxxxxxxxxxxx.supabase.co',
  supabaseAnonKey: 'sb_publishable_xxxxxxxxxxxxxxxxx'
};
```

A chave pública pode ficar no repositório porque o acesso aos dados é bloqueado pelas políticas RLS. **Nunca use a chave `service_role` no site.**

## 3. Configurar autenticação e redirecionamentos

No Supabase, abra as configurações de autenticação e defina:

- **Site URL:** a URL final do aplicativo;
- **Redirect URLs:** adicione a mesma URL do GitHub Pages e, durante testes, `http://localhost:8000/`.

Exemplo de projeto no GitHub Pages:

```text
https://seu-usuario.github.io/robert-haus-webapp/
```

A confirmação de e-mail costuma vir habilitada. Depois de criar a primeira conta, confirme o e-mail antes de entrar.

Para uso privado, depois de criar sua conta, você pode desabilitar novos cadastros no Supabase. O botão “Criar conta” continuará aparecendo, mas novas contas serão recusadas pelo servidor.

## 4. Testar localmente

Não abra apenas o arquivo `index.html` com duplo clique. Inicie um servidor local dentro da pasta:

### Python

```bash
python -m http.server 8000
```

Depois acesse:

```text
http://localhost:8000/
```

## 5. Publicar no GitHub Pages

1. Crie um repositório no GitHub.
2. Envie **todos os arquivos desta pasta para a raiz do repositório**.
3. Abra **Settings → Pages**.
4. Em **Build and deployment**, escolha **Deploy from a branch**.
5. Selecione a branch `main` e a pasta `/ (root)`.
6. Salve.
7. Copie a URL publicada e cadastre-a no Supabase em **Site URL** e **Redirect URLs**.

## 6. Primeiro acesso e migração dos dados antigos

No mesmo navegador em que você utilizava a versão anterior:

1. publique/configure o novo aplicativo;
2. abra o novo sistema;
3. crie ou entre na sua conta;
4. aguarde aparecer **Sincronizado** no menu lateral.

Se a conta ainda não tiver dados na nuvem, o aplicativo detectará os dados antigos do `localStorage`, enviará os registros e migrará anexos incorporados para o Storage.

Depois disso, use o mesmo e-mail e senha nos demais dispositivos.

## Segurança e funcionamento

- Cada conta acessa somente o próprio registro e a própria pasta de anexos.
- Contas diferentes têm bases separadas.
- Para acessar o mesmo escritório em vários dispositivos, entre com a mesma conta.
- O cache offline ajuda em quedas de conexão, mas alterações simultâneas em vários dispositivos devem ser evitadas.
- A última alteração sincronizada substitui a versão anterior do documento de dados.
- Continue exportando backups JSON periodicamente.

## Arquivos principais

| Arquivo | Função |
|---|---|
| `index.html` | Aplicativo completo |
| `config.js` | URL e chave pública do Supabase |
| `supabase-setup.sql` | Banco, RLS, realtime e Storage |
| `manifest.webmanifest` | Instalação como PWA |
| `service-worker.js` | Cache e abertura offline |
| `.nojekyll` | Publicação direta no GitHub Pages |

## Limitações desta versão

Esta implementação foi preparada para o proprietário acessar o mesmo escritório em vários dispositivos. Ela não possui ainda permissões por membro da equipe, perfis de administrador, histórico de versões ou resolução avançada de conflitos simultâneos.

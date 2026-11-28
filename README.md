# LazyVim para a 42 com Docker

Ambiente para editar, compilar e depurar projetos da 42 em Linux, com Ubuntu
24.04, Neovim 0.12 e a configuração do [lazy-42](https://github.com/Solractys/lazy-42).
O Docker Engine com Compose v2 e BuildKit (ou o Docker Desktop) precisa estar
disponível na máquina. A imagem suporta `amd64` e `arm64`.

## Primeira execução

1. Copie `.env.example` para `.env`. Preencha `USER42` e `MAIL42` com seu
   login e e-mail da intra. Para abrir um projeto existente, informe o caminho
   absoluto da pasta em `PROJECT_DIR`. O padrão é a pasta deste ambiente.
2. No Linux com Docker convencional, ajuste `CADET_UID` e `CADET_GID` para os
   valores de `id -u` e `id -g` se forem diferentes de 1000. Assim, os arquivos
   criados no projeto pertencem ao seu usuário. No Linux com Docker rootless,
   use `CADET_UID=0` e `CADET_GID=0` para usar o mapeamento do seu usuário do host.
3. Na pasta deste ambiente, execute:

   ```sh
   docker compose build
   docker compose run --rm cadet
   ```

A primeira abertura baixa os plugins e parsers. O build e essa instalação
precisam de acesso à internet. O volume do Docker guarda os plugins, os
parsers e o estado do Neovim entre execuções. Para exibir os ícones, selecione
uma Nerd Font no terminal da máquina.

## Acesso de qualquer diretório

Adicione a linha abaixo ao `~/.bashrc` ou `~/.zshrc`, usando o caminho
absoluto deste repositório:

```sh
alias cadet='"/caminho/para/docker-nvim/bin/cadet"'
```

Abra um novo terminal e execute `cadet` de dentro da pasta do seu projeto.
A pasta atual será montada em `/workspace`, e o comando abrirá o Bash ali.
Use `nvim`, `make`, `git` e as demais ferramentas na sessão. Ao sair com
`exit`, o contêiner é removido e os arquivos do projeto ficam no host.

Você também pode executar um comando avulso:

```sh
cadet nvim main.c
cadet make
cadet norminette
```

O alias lê o login, o e-mail e os ajustes de permissões do `.env` deste
ambiente. Para o alias, a pasta de onde você chama `cadet` tem prioridade
sobre `PROJECT_DIR`.

## Uso diário com Compose

```sh
docker compose run --rm cadet nvim main.c
docker compose run --rm cadet bash
docker compose run --rm cadet make
```

Use <kbd>F1</kbd> para inserir o header da 42. O <kbd>Espaço</kbd> é o
`<leader>`. Use `<leader>cn` para rodar a Norminette no arquivo atual,
`<leader>cN` no projeto inteiro e `<leader>cf` para formatar. O linter também
roda ao salvar e ao sair do modo de inserção.

O `clangd` vem instalado na imagem e preserva as opções do lazy-42. Se o
projeto usa includes ou flags próprias, rode `bear -- make` dentro do
contêiner para gerar o `compile_commands.json` no diretório do projeto.
O Make precisa executar comandos de compilação para o Bear registrá-los.

## Verificação

```sh
docker compose run --rm cadet bash -ec '
  nvim --version | head -n 1
  clangd --version
  tree-sitter --version
  norminette --version
  c_formatter_42 --help >/dev/null
  cc --version | head -n 1
'
```

No Neovim, rode `:checkhealth`. Abra um arquivo C dentro de um projeto
com Git ou com `compile_commands.json` e use `:LspInfo` para verificar o
`clangd`. Confira o login e o e-mail no header inserido com <kbd>F1</kbd>.

# LazyVim para a 42 com Docker

Ambiente para editar, compilar e depurar projetos da 42 em Linux, com Ubuntu
24.04, Neovim 0.12 e a configuração do [lazy-42](https://github.com/Solractys/lazy-42).
O Docker Engine com Compose v2 e BuildKit (ou o Docker Desktop) precisa estar
disponível na máquina. A imagem suporta `amd64` e `arm64`.

## Primeira execução

1. Copie `.env.example` para `.env`. Preencha `USER42` e `MAIL42` com seu
   login e e-mail da intra. Para abrir um projeto existente, informe o caminho
   absoluto da pasta em `PROJECT_DIR`. O padrão é a pasta deste ambiente.
2. Configure o alias da seção abaixo e execute `cadet` na pasta do projeto.
   Na primeira execução, o launcher constrói a imagem para os IDs detectados.

A primeira abertura baixa os plugins e parsers. O build e essa instalação
precisam de acesso à internet. Os volumes do Docker guardam a configuração,
os plugins, os parsers e o estado do Neovim entre execuções. Para exibir os
ícones, selecione uma Nerd Font no terminal da máquina.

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

No Linux com Docker convencional, o launcher usa os IDs do usuário do host.
Com Docker rootless, usa UID e GID `0` no contêiner, que correspondem ao
usuário que executa o daemon. Se você já definiu `CADET_UID` e `CADET_GID` no
`.env`, esses valores têm prioridade. Remova as duas linhas para usar a
detecção automática. A pasta do projeto precisa permitir escrita ao
usuário do host.

Use `cadet --build` para reconstruir a imagem e abrir o Bash.

## Personalizar o Neovim

Na primeira sessão com o volume de configuração, o Docker copia o lazy-42
da imagem para `~/.config/nvim`. Para mudar uma opção, execute
`nvim ~/.config/nvim/lua/config/options.lua` dentro do `cadet` e salve.
As alterações ficam disponíveis nas próximas sessões, inclusive ao abrir o
`cadet` de outro projeto. Reconstruir a imagem preserva a configuração
do volume existente. Mantenha os mesmos valores de `CADET_UID` e
`CADET_GID` para continuar usando o mesmo volume.

Para verificar o fluxo em duas sessões, use uma opção visível, como a
numeração relativa:

1. Execute `cadet` e abra `nvim ~/.config/nvim/lua/config/options.lua`.
2. Adicione `vim.opt.relativenumber = false`, salve com `:wq` e saia do
   Bash com `exit`.
3. Execute `cadet nvim` e digite `:set relativenumber?`. O resultado
   esperado é `norelativenumber`.

## Uso direto com Compose

Ao chamar o Compose diretamente, defina `CADET_UID` e `CADET_GID` no
`.env` se precisar de valores diferentes do padrão `1000:1000`, e execute
`docker compose build` antes da primeira sessão.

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

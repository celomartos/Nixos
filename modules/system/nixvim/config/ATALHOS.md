# Atalhos Neovim (Nixvim)

`<leader>` é `\\`. `n`: normal; `i`: inserção; `v`: visual; `o`: operador-pendente.

## LSP

| Atalho | Ação |
|---|---|
| `gd` | Ir à definição |
| `gr` | Buscar referências |
| `K` | Documentação do símbolo |
| `<leader>rn` | Renomear símbolo |
| `<leader>ca` | Ações de código |
| `<leader>e` | Mostrar diagnóstico sob o cursor |

## Busca e Explorer (Snacks)

| Atalho | Ação |
|---|---|
| `<leader>ff` | Buscar arquivos |
| `<leader>fg` | Buscar texto no projeto |
| `<CR>` / `l` | Abrir item / entrar no diretório |
| `h` / `<BS>` | Fechar diretório / subir um nível |
| `a` / `r` | Criar / renomear |
| `c` / `m` | Copiar / mover |
| `d` | Enviar à lixeira |
| `y` / `p` | Copiar caminho / colar |
| `o` | Abrir com aplicativo do sistema |
| `<Tab>` / `<S-Tab>` | Selecionar / desmarcar |
| `u` / `P` | Atualizar / alternar preview |
| `H` / `I` / `Z` | Ocultos / ignorados / fechar diretórios |
| `.` / `<C-c>` | Focar diretório atual / definir diretório da aba |
| `<leader>/` | Buscar no diretório |

## Edição e snippets

| Atalho | Ação |
|---|---|
| `gcc` / `gbc` | Comentar linha / bloco |
| `gc{movimento}` / `gb{movimento}` | Comentar movimento / seleção |
| `sa` / `sd` / `sr` | Adicionar / remover / substituir surround |
| `<C-l>` / `<C-h>` | Próximo / anterior campo do snippet |
| `main` | Snippet de função principal em C/C++ |
| `<C-Space>` | Abrir autocomplete |
| `<C-n>` / `<C-p>` | Próxima / anterior sugestão |
| `<C-e>` | Fechar autocomplete |
| `<CR>` | Aceitar sugestão |

## Git

| Atalho | Ação |
|---|---|
| `]h` / `[h`, `]c` / `[c` | Próximo / anterior hunk |
| `<leader>hp` / `<leader>hd` | Preview / diff inline |
| `<leader>hD` | Diff do arquivo contra HEAD |
| `<leader>hr` / `<leader>hR` | Resetar hunk / buffer |
| `<leader>hb` / `<leader>hB` | Histórico da linha / alternar blame |
| `<leader>hq` | Enviar hunks ao Quickfix |

`nvim-autopairs` fecha pares automaticamente. Não há atalho de salvamento personalizado.

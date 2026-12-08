# Atividade prática de RPA — entrega

**Aluno:** Alberto Cesar Pinheiro (GitHub: [albertojbe](https://github.com/albertojbe))
**Disciplina:** Tópicos Especiais em Sistemas de Informação
**Professor:** Elvys Soares
**Data:** 08/12/2026

**Repositório da entrega:** https://github.com/albertojbe/rpa-trello

A página inicial do repositório ([README.md](README.md)) apresenta os entregáveis com links diretos para cada arquivo; este documento é o relatório completo enviado no Classroom.

## O que foi feito

Foi subido o [Trello app do workshop](https://github.com/filiphric/trelloapp-workshop-app) (React + Vite + json-server), criado o quadro **Projeto RPA** com 3 listas (**A fazer**, **Fazendo**, **Feito**) e 9 cartões, sendo 2 concluídos. Um cartão teve o prazo alterado pela tela de detalhes (de 11/12 para 21/12, exibido como `Dec 20 2026` no navegador em fuso UTC-3).

O robô `robo/tarefas.robot` abre `http://localhost:3000` no navegador, entra no quadro pelo nome, percorre listas e cartões **lendo a tela** pelos atributos `data-test-id`, monta uma tabela e salva `tarefas.xlsx`. A execução de referência terminou com **1 task, 1 passed, 0 failed**.

## Arquivos entregues

| Arquivo | Conteúdo |
| :-- | :-- |
| `robo/tarefas.robot` | Robô principal (RPA pela tela) |
| `robo/tarefas_api.robot` | Desafio 5 — versão que lê os mesmos dados pela API |
| `robo/cadastrar_dados.mjs` | Carga inicial do quadro (idempotente) |
| `robo/capturar_tela.py` | Gera a captura de tela do quadro |
| `robo/requirements.txt` | Versões fixadas para reproduzir o ambiente |
| `robo/saida/tarefas.xlsx` | Planilha da execução aprovada (abas `Tarefas`, `A fazer`, `Fazendo`, `Feito`) |
| `robo/saida/log.html` | Log detalhado da execução aprovada |
| `robo/saida/report.html` e `output.xml` | Resumo PASS e resultado XML |
| `robo/saida/quadro-projeto-rpa.png` | Captura de tela do quadro usado |
| `robo/saida_api/` | Execução e planilha da versão via API |
| `robo/saida_teste_erro/log.html` | Evidência do desafio 4 (quadro inexistente → mensagem clara) |

## Como reproduzir

```sh
# 1) App (terminal 1)
cd trelloapp
cp .env_example .env
npm install
npm start

# 2) Dados (terminal 2, na raiz rpa-trello)
node robo/cadastrar_dados.mjs

# 3) Robô
cd robo
python3.11 -m venv .venv          # Python 3.11 recomendado
.venv/bin/pip install -r requirements.txt
RPA_SELENIUM_BINARY_LOCATION=/usr/bin/chromium \
  .venv/bin/robot --outputdir saida tarefas.robot
```

No Windows, com Chrome instalado, basta `.venv\Scripts\activate`, `pip install -r requirements.txt` e `robot --outputdir saida tarefas.robot`. A variável `RPA_SELENIUM_BINARY_LOCATION` só é necessária nesta máquina, onde o navegador é o Chromium e não o Chrome. Para trocar de quadro sem editar o arquivo: `--variable QUADRO:"Nome do quadro"`.

### Notas de ambiente encontradas

* O Node 26 instalado na máquina quebra o app (`buffer-equal-constant-time` usa `SlowBuffer`, removido nas versões novas). O servidor foi executado com **Node 22.15.0**; use Node 20 ou 22.
* O Python do sistema é 3.14, incompatível com o RPA Framework; o ambiente usa **Python 3.11.18**.
* `rpaframework 34.1.0` junto com `webdriver-manager 4.1.2` falha ao detectar a versão do navegador. O `requirements.txt` fixa `webdriver-manager==4.0.2`, que resolve o problema.

## Desafios extras implementados

1. **Hora da extração** — coluna `Extraído em` (`DateTime.Get Current Date`).
2. **Uma aba por lista** — além da aba `Tarefas`, o workbook ganha uma aba por lista (`Create Worksheet` + `Filter Table By Column`).
3. **Descrição do cartão** — o robô clica em cada cartão, lê a descrição no painel de detalhes com `Get Property ... value` (o campo é um `textarea` controlado pelo React, então `Get Value`, que lê o atributo, devolve vazio) e fecha o painel.
4. **Exceções** — se o quadro não existir, `Abrir o quadro` encerra com `Quadro "..." não encontrado em ... Confira o nome exato do quadro e se o app está rodando.`, em vez de um erro de seletor.
5. **Tela ou API?** — `tarefas_api.robot` usa `RPA.HTTP`/`RequestsLibrary` com `Accept: application/json`. Comparação medida nesta máquina:

| | Pela tela | Pela API |
| :-- | :-- | :-- |
| Tempo de execução | ~5,4 s | ~0,5 s (~11× mais rápida) |
| Linhas de código | 117 | 68 |
| Depende do navegador/driver | Sim | Não |
| Se a tela mudar (ex.: trocar `div` por `section`, sair do `data-test-id`) | Quebra; precisa ajustar seletores | Não é afetada |
| Se a API mudar (nomes/rotas dos campos) | Não é afetada | Quebra; precisa ajustar o JSON |
| Fidelidade ao que a pessoa vê | Alta (inclusive formatação da data) | Baixa: a data ISO `2026-12-21` vira `Dec 21`, enquanto a tela mostra `Dec 20` por causa do fuso horário |

Conclusão: a leitura pela tela é mais lenta e mais frágil a mudanças visuais, mas valida exatamente o que o usuário vê. A API é muito mais rápida e curta, porém ignora apresentação e validações da interface.

## Fragilidade do robô e proteção

O robô depende diretamente da estrutura HTML e dos atributos `data-test-id` do app: se uma atualização trocar a tag do cartão, renomear um `data-test-id`, mudar a forma de abrir o painel de detalhes ou fizer a descrição deixar de ser um `textarea`, os seletores XPath/CSS deixam de encontrar os elementos e a tarefa falha; mudanças de layout (drag and drop, listas virtualizadas, paginação ou cartões que só aparecem após rolagem) também podem fazer o robô contar ou ler menos cartões do que existe, e uma alteração no formato da data exibida pode gerar valores diferentes na planilha. Para me proteger, concentro todos os seletores em poucos pontos das palavras-chave (`Abrir o quadro`, `Coletar tarefas do quadro` e `Ler descrição do cartão`), uso exclusivamente os atributos estáveis `data-test-id` em vez de classes ou posições do Tailwind, mantenho esperas explícitas (`Wait Until ...`, `Wait Until Page Does Not Contain`)para absorver carregamento assíncrono, e trato caminhos opcionais com `Run Keyword And Return Status` para que um detalhe ausente não derrube a execução. Além disso, registro cada valor lido no `log.html`, valido a contagem de linhas contra a contagem de cartões e mantenho `tarefas_api.robot` como uma segunda fonte de verdade: se a tela mudar, a versão via API continua funcionando e serve para conferir rapidamente se a diferença veio do robô ou do app. Em um cenário real, eu transformaria esses seletores em variáveis configuráveis e adicionaria uma verificação final de consistência (número de cartões na tela × linhas da planilha) antes de dar a execução como aprovada.

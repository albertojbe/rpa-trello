# Atividade prática de RPA — quadro "Projeto RPA"

**Aluno:** Alberto Cesar Pinheiro · **GitHub:** [albertojbe](https://github.com/albertojbe)
**Disciplina:** Tópicos Especiais em Sistemas de Informação
**Professor:** Elvys Soares · **Data:** 08/12/2026

> Este repositório reúne os entregáveis da atividade. O arquivo enviado no **Classroom** é [`ENTREGA.md`](ENTREGA.md), que aponta para este endereço. Use os links abaixo para abrir cada evidência diretamente no GitHub.

---

## Entregáveis — clique para abrir

| Entregável | Arquivo no repositório |
| :-- | :-- |
| Relatório enviado no Classroom | [ENTREGA.md](ENTREGA.md) |
| Robô principal (leitura pela tela) | [robo/tarefas.robot](robo/tarefas.robot) |
| Planilha da execução aprovada | [robo/saida/tarefas.xlsx](robo/saida/tarefas.xlsx) |
| Log da execução aprovada | [robo/saida/log.html](robo/saida/log.html) |
| Resumo da execução (PASS) | [robo/saida/report.html](robo/saida/report.html) |
| Resultado em XML | [robo/saida/output.xml](robo/saida/output.xml) |
| Captura de tela do quadro | [robo/saida/quadro-projeto-rpa.png](robo/saida/quadro-projeto-rpa.png) |
| Robô alternativo via API (desafio 5) | [robo/tarefas_api.robot](robo/tarefas_api.robot) |
| Planilha e log da versão via API | [saida_api/tarefas_api.xlsx](robo/saida_api/tarefas_api.xlsx) · [log.html](robo/saida_api/log.html) |
| Prova do tratamento de quadro inexistente (desafio 4) | [saida_teste_erro/log.html](robo/saida_teste_erro/log.html) |
| Carga inicial do quadro | [robo/cadastrar_dados.mjs](robo/cadastrar_dados.mjs) |
| Script da captura de tela | [robo/capturar_tela.py](robo/capturar_tela.py) |
| Versões fixadas do ambiente | [robo/requirements.txt](robo/requirements.txt) |
| Código do Trello app usado | [trelloapp/](trelloapp/) |

> **Dica:** arquivos `.html` são exibidos pelo GitHub como código-fonte. Para ver o log e o relatório renderizados, baixe o arquivo (botão **Download raw file**) e abra no navegador.

---

## Resultado da execução de referência

**1 task, 1 passed, 0 failed — PASS.** Confirmação em [report.html](robo/saida/report.html).

| Verificação | Resultado |
| :-- | :-- |
| Linhas da planilha (sem cabeçalho) | 9 — uma por cartão |
| Cartões concluídos | 2, gravados como `Concluída` |
| Colunas | `Lista`, `Tarefa`, `Prazo`, `Status`, `Descrição`, `Extraído em` |
| Abas da planilha | `Tarefas`, `A fazer`, `Fazendo`, `Feito` |
| Acentos | preservados (ex.: `Revisão do relatório`) |
| Log | valores lidos em `Get Text` aparecem em [log.html](robo/saida/log.html) |

### Amostra da planilha

| Lista | Tarefa | Prazo | Status |
| :-- | :-- | :-- | :-- |
| A fazer | Revisão do relatório | Dec 20 2026 | Pendente |
| A fazer | Levantar requisitos | Dec 10 2026 | Pendente |
| Fazendo | Modelar o banco | Dec 10 2026 | Pendente |
| Feito | Criar o repositório | Dec 10 2026 | Concluída |

### Quadro usado

![Quadro Projeto RPA com três listas e nove cartões](robo/saida/quadro-projeto-rpa.png)

---

## Desafios extras implementados

1. **Hora da extração** — coluna `Extraído em`, gerada com `DateTime.Get Current Date`.
2. **Uma aba por lista** — a planilha tem a aba `Tarefas` e uma aba para cada lista.
3. **Descrição do cartão** — o robô abre cada cartão, lê o `textarea` de descrição e fecha o painel.
4. **Exceções** — quadro inexistente encerra com mensagem clara, sem erro de seletor ([evidência](robo/saida_teste_erro/log.html)).
5. **Tela ou API?** — [versão via API](robo/tarefas_api.robot), com comparação no [relatório](ENTREGA.md#desafios-extra-implementados): ~5,4 s pela tela contra ~0,5 s pela API; 117 contra 68 linhas de código.

O parágrafo exigido sobre o que quebraria o robô e como se proteger está em [ENTREGA.md](ENTREGA.md#fragilidade-do-robô-e-proteção).

---

## Como executar

```sh
# Terminal 1 — subir o app (use Node 20 ou 22)
cd trelloapp
cp .env_example .env
npm install
npm start

# Terminal 2 — carregar os dados do quadro
node robo/cadastrar_dados.mjs

# Terminal 2 — executar o robô (Python 3.11)
cd robo
python3.11 -m venv .venv
.venv/bin/pip install -r requirements.txt
RPA_SELENIUM_BINARY_LOCATION=/usr/bin/chromium \
  .venv/bin/robot --outputdir saida tarefas.robot
```

No Windows com Chrome instalado, basta ativar o `.venv`, instalar o `requirements.txt` e rodar `robot --outputdir saida tarefas.robot`. A variável `RPA_SELENIUM_BINARY_LOCATION` só é necessária nesta máquina, onde o navegador é o Chromium. Para usar outro quadro: `--variable QUADRO:"Nome do quadro"`.

**Notas de ambiente:** Node 26 quebra o Vite do app (uso de `SlowBuffer` em `buffer-equal-constant-time`); Python 3.14 é incompatível com o RPA Framework; `webdriver-manager` foi fixado em `4.0.2` para evitar falha na detecção da versão do navegador. Detalhes em [ENTREGA.md](ENTREGA.md#notas-de-ambiente-encontradas).

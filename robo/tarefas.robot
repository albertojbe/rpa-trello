*** Settings ***
Documentation    Lê as tarefas de um quadro do Trello app pela tela e gera tarefas.xlsx.
...              Desafios incluídos: data/hora da extração, aba por lista, descrição
...              do cartão e mensagem clara quando o quadro não existe.
Library          RPA.Browser.Selenium
Library          RPA.Tables
Library          RPA.Excel.Files
Library          DateTime
Library          Collections
Task Teardown    Close All Browsers


*** Variables ***
${URL}           http://localhost:3000
${QUADRO}        Projeto RPA
${BROWSER}       chrome
${HEADLESS}      ${False}
@{COLUNAS}       Lista    Tarefa    Prazo    Status    Descrição    Extraído em


*** Tasks ***
Exportar tarefas do quadro
    Abrir o quadro    ${QUADRO}
    ${tarefas}=    Coletar tarefas do quadro
    Salvar em Excel    ${tarefas}


*** Keywords ***
Abrir o quadro
    [Arguments]    ${nome}
    Open Available Browser    ${URL}    browser_selection=${BROWSER}    headless=${HEADLESS}
    Wait Until Element Is Visible    css:[data-test-id="board-list"]    timeout=20s
    ${encontrou}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    xpath://div[@data-test-id="board-item"][.//h2[normalize-space()="${nome}"]]
    ...    timeout=10s
    IF    not ${encontrou}
        Fail    Quadro "${nome}" não encontrado em ${URL}. Confira o nome exato do quadro e se o app está rodando.
    END
    Click Element    xpath://div[@data-test-id="board-item"][.//h2[normalize-space()="${nome}"]]
    Wait Until Element Is Visible    css:[data-test-id="board-detail"]    timeout=20s
    Wait Until Element Is Visible    css:[data-test-id="list"]    timeout=20s
    Wait Until Page Does Not Contain    Loading cards    timeout=20s

Coletar tarefas do quadro
    ${tabela}=    Create Table    columns=${COLUNAS}
    ${extraido}=    Get Current Date    result_format=%Y-%m-%d %H:%M:%S
    ${qtd_listas}=    Get Element Count    css:[data-test-id="list"]
    FOR    ${i}    IN RANGE    1    ${qtd_listas + 1}
        ${lista}=    Set Variable    xpath:(//div[@data-test-id="list"])[${i}]
        ${nome_lista}=    Get Value    ${lista}//input[@data-test-id="list-name"]
        ${qtd_cartoes}=    Get Element Count    ${lista}//div[@data-test-id="card"]
        FOR    ${j}    IN RANGE    1    ${qtd_cartoes + 1}
            ${cartao}=    Set Variable
            ...    xpath:((//div[@data-test-id="list"])[${i}]//div[@data-test-id="card"])[${j}]
            ${tarefa}=    Get Text    ${cartao}//div[@data-test-id="card-text"]
            ${prazo}=    Get Text    ${cartao}//div[@data-test-id="due-date"]
            ${concluida}=    Run Keyword And Return Status
            ...    Checkbox Should Be Selected    ${cartao}//input[@data-test-id="card-checkbox"]
            ${status}=    Set Variable If    ${concluida}    Concluída    Pendente
            ${descricao}=    Ler descrição do cartão    ${cartao}
            ${linha}=    Create Dictionary
            ...    Lista=${nome_lista}
            ...    Tarefa=${tarefa}
            ...    Prazo=${prazo}
            ...    Status=${status}
            ...    Descrição=${descricao}
            ...    Extraído em=${extraido}
            Add Table Row    ${tabela}    ${linha}
        END
    END
    RETURN    ${tabela}

Ler descrição do cartão
    [Arguments]    ${cartao}
    ${abriu}=    Run Keyword And Return Status
    ...    Click Element    ${cartao}//div[@data-test-id="card-text"]
    IF    not ${abriu}
        RETURN    ${EMPTY}
    END
    ${detalhe}=    Set Variable    xpath://div[@data-test-id="card-detail"]
    ${visivel}=    Run Keyword And Return Status    Wait Until Element Is Visible    ${detalhe}    timeout=5s
    IF    not ${visivel}
        RETURN    ${EMPTY}
    END
    # Get Value lê o atributo; em textarea controlado pelo React o texto está na propriedade.
    ${descricao}=    Get Property    ${detalhe}//textarea[@data-test-id="card-description"]    value
    ${fechou}=    Run Keyword And Return Status    Click Element    ${detalhe}//*[@data-test-id="cancel"]
    IF    not ${fechou}
        Click Element At Coordinates    css:[data-test-id="card-detail-backdrop"]    5    5
    END
    Run Keyword And Return Status    Wait Until Element Is Not Visible    ${detalhe}    timeout=5s
    RETURN    ${descricao}

Salvar em Excel
    [Arguments]    ${tabela}
    Create Workbook    ${OUTPUT DIR}${/}tarefas.xlsx    sheet_name=Tarefas
    Append Rows To Worksheet    ${tabela}    header=${TRUE}
    ${nomes_listas}=    Obter nomes das listas    ${tabela}
    FOR    ${nome}    IN    @{nomes_listas}
        ${linhas_da_lista}=    Copy Table    ${tabela}
        Filter Table By Column    ${linhas_da_lista}    Lista    ==    ${nome}
        Create Worksheet    name=${nome}    content=${linhas_da_lista}    header=${TRUE}    exist_ok=${TRUE}
    END
    Save Workbook

Obter nomes das listas
    [Arguments]    ${tabela}
    ${nomes}=    Create List
    ${valores}=    Get Table Column    ${tabela}    Lista
    FOR    ${nome}    IN    @{valores}
        ${ja_existe}=    Run Keyword And Return Status    Should Contain    ${nomes}    ${nome}
        IF    not ${ja_existe}
            Append To List    ${nomes}    ${nome}
        END
    END
    RETURN    ${nomes}

*** Settings ***
Documentation    Desafio extra: versão alternativa que lê os mesmos dados pela API
...              do app (json-server), sem abrir navegador. Comparar com tarefas.robot.
Library          RPA.HTTP
Library          RPA.Tables
Library          RPA.Excel.Files
Library          DateTime
Library          Collections


*** Variables ***
${URL}           http://localhost:3000
${QUADRO}        Projeto RPA
@{COLUNAS}       Lista    Tarefa    Prazo    Status    Descrição    Extraído em


*** Tasks ***
Exportar tarefas pela API
    ${tabela}=    Coletar tarefas pela API    ${QUADRO}
    Create Workbook    ${OUTPUT DIR}${/}tarefas_api.xlsx    sheet_name=Tarefas
    Append Rows To Worksheet    ${tabela}    header=${TRUE}
    Save Workbook


*** Keywords ***
Coletar tarefas pela API
    [Arguments]    ${nome}
    &{headers}=    Create Dictionary    Accept=application/json
    Create Session    trello_api    ${URL}    headers=${headers}
    ${board}=    Buscar quadro por nome    ${nome}
    ${extraido}=    Get Current Date    result_format=%Y-%m-%d %H:%M:%S
    ${tabela}=    Create Table    columns=${COLUNAS}

    ${resposta}=    GET On Session    trello_api    url=/api/lists?boardId=${board}[id]
    @{listas}=    Set Variable    ${resposta.json()}
    FOR    ${lista}    IN    @{listas}
        ${resposta}=    GET On Session    trello_api    url=/api/cards?listId=${lista}[id]
        @{cartoes}=    Set Variable    ${resposta.json()}
        FOR    ${cartao}    IN    @{cartoes}
            ${deadline}=    Set Variable    ${cartao}[deadline]
            ${prazo}=    Evaluate    datetime.datetime.strptime($deadline, '%Y-%m-%d').strftime('%b %d %Y')    modules=datetime
            ${status}=    Set Variable If    ${cartao}[completed]    Concluída    Pendente
            ${linha}=    Create Dictionary
            ...    Lista=${lista}[name]
            ...    Tarefa=${cartao}[name]
            ...    Prazo=${prazo}
            ...    Status=${status}
            ...    Descrição=${cartao}[description]
            ...    Extraído em=${extraido}
            Add Table Row    ${tabela}    ${linha}
        END
    END
    RETURN    ${tabela}

Buscar quadro por nome
    [Arguments]    ${nome}
    ${resposta}=    GET On Session    trello_api    url=/api/boards?name=${nome}
    @{boards}=    Set Variable    ${resposta.json()}
    IF    not ${boards}
        Fail    Quadro "${nome}" não encontrado pela API em ${URL}.
    END
    FOR    ${board}    IN    @{boards}
        ${nome_encontrado}=    Set Variable    ${board}[name]
        IF    '${nome_encontrado}' == '${nome}'
            RETURN    ${board}
        END
    END
    Fail    Quadro "${nome}" não encontrado pela API em ${URL}.

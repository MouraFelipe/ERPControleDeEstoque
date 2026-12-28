*** Settings ***
Documentation       Passos do ERP Controle de Estoque.
Library             RequestsLibrary
Resource            flutter.resource


*** Variables ***
${URL}              http://localhost:5010
${SEM_TELA}         True
# Usuário fictício, criado pelo sql/DadosDeTeste.sql
${USUARIO}          carlos@empresa.com
${SENHA}            123456


*** Keywords ***
Abrir ERP
    New Browser    chromium    headless=${SEM_TELA}
    New Context    viewport={'width': 1280, 'height': 900}    locale=pt-BR
    Abrir App Flutter    ${URL}
    Elemento Deve Aparecer No Flutter    login-entrar

Fechar ERP
    Run Keyword If Test Failed    Take Screenshot    fullPage=True
    Close Browser    ALL

Entrar Com
    [Arguments]    ${usuario}    ${senha}
    Preencher No Flutter    login-email    ${usuario}
    Preencher No Flutter    login-senha    ${senha}
    Clicar No Flutter    login-entrar

Entrar No ERP
    Entrar Com    ${USUARIO}    ${SENHA}
    Elemento Deve Aparecer No Flutter    inicio-novo-produto

Cadastrar Produto
    [Arguments]    ${descricao}    ${codigo}
    Clicar No Flutter    inicio-novo-produto
    Preencher No Flutter    produto-descricao    ${descricao}
    Preencher No Flutter    produto-codigo-barras    ${codigo}
    Clicar No Flutter    produto-salvar

Pesquisar Produto
    [Arguments]    ${codigo}
    [Documentation]    Chega à lista pelo menu lateral, como o usuário faz.
    Clicar No Flutter    menu-abrir
    Clicar No Flutter    menu-produtos
    Preencher No Flutter    produtos-pesquisa    ${codigo}

Gerar Código De Barras
    [Documentation]    13 dígitos tirados do relógio, para não repetir entre execuções.
    ${codigo}=    Evaluate    str(int(time.time() * 1000))    modules=time
    RETURN    ${codigo}

Produto Deve Estar Na API
    [Documentation]    Confere se o produto foi mesmo gravado, e uma vez só.
    [Arguments]    ${descricao}    ${codigo}
    ${filtro}=    Create Dictionary    query=${codigo}
    ${resposta}=    POST    ${URL}/api/Produtos/tudo    json=${filtro}    expected_status=200
    ${produtos}=    Set Variable    ${resposta.json()}
    Length Should Be    ${produtos}    1
    Should Be Equal    ${produtos}[0][descricao]    ${descricao}
    Should Be Equal    ${produtos}[0][codBarras]    ${codigo}

*** Settings ***
Documentation       Palavras-chave para testar telas em Flutter Web.
...
...                 O Flutter desenha a tela num canvas, então o navegador não vê botões nem campos.
...                 Com a acessibilidade ligada, ele cria uma cópia da tela em HTML, e é nela que o robô mexe.
...                 O identificador vem do código Dart: ``Semantics(identifier: 'login-entrar', child: ...)``.
...
...                 Este arquivo não conhece o ERP: serve para qualquer aplicação em Flutter Web.
Library             Browser


*** Variables ***
${ESPERA_FLUTTER}       15s
${ESPERA_ABERTURA}      60s


*** Keywords ***
Abrir App Flutter
    [Documentation]    Abre a aplicação numa página nova e deixa a tela visível para o robô.
    [Arguments]    ${url}
    New Page    ${url}
    Ligar Acessibilidade Do Flutter

Ligar Acessibilidade Do Flutter
    [Documentation]    Aperta o botão escondido que o Flutter oferece aos leitores de tela.
    ...    Precisa ser feito de novo sempre que a página recarrega.
    Wait For Elements State    css=flt-semantics-placeholder    attached    ${ESPERA_ABERTURA}
    Evaluate JavaScript    css=flt-semantics-placeholder    (botao) => botao.click()
    Wait For Elements State    css=flt-semantics >> nth=0    attached    ${ESPERA_FLUTTER}

Clicar No Flutter
    [Arguments]    ${identificador}
    ${elemento}=    Localizar No Flutter    ${identificador}
    Wait For Elements State    ${elemento}    visible    ${ESPERA_FLUTTER}
    Click    ${elemento}

Preencher No Flutter
    [Documentation]    Digita tecla por tecla e confere se o campo ficou com o texto.
    [Arguments]    ${identificador}    ${texto}
    ${campo}=    Localizar Campo No Flutter    ${identificador}
    Wait Until Keyword Succeeds    3x    1s    Digitar E Conferir    ${campo}    ${texto}

Deve Aparecer No Flutter
    [Documentation]    Procura o texto na tela, sem precisar de identificador.
    [Arguments]    ${texto}    ${espera}=${ESPERA_FLUTTER}
    Wait For Elements State
    ...    css=flt-semantics:has-text("${texto}"), flt-semantics [aria-label*="${texto}"], flt-semantics[aria-label*="${texto}"] >> nth=0
    ...    attached
    ...    ${espera}

Elemento Deve Aparecer No Flutter
    [Arguments]    ${identificador}    ${espera}=${ESPERA_FLUTTER}
    ${elemento}=    Localizar No Flutter    ${identificador}
    Wait For Elements State    ${elemento}    visible    ${espera}

Localizar No Flutter
    [Arguments]    ${identificador}
    RETURN    css=[flt-semantics-identifier="${identificador}"]

Localizar Campo No Flutter
    [Documentation]    O campo de texto fica dentro do elemento que tem o identificador.
    [Arguments]    ${identificador}
    RETURN    css=[flt-semantics-identifier="${identificador}"] >> css=input, textarea

Digitar E Conferir
    [Arguments]    ${campo}    ${texto}
    Wait For Elements State    ${campo}    visible    ${ESPERA_FLUTTER}
    Click    ${campo}
    Type Text    ${campo}    ${texto}    delay=20ms
    Get Property    ${campo}    value    ==    ${texto}

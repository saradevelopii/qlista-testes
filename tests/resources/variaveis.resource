*** Comments ***
variáveis globais: url, timeouts, navegador e dados de teste. a BASE_URL é o único valor
que muda entre ambientes e não deve ser escrita em outro lugar


*** Variables ***
# --- ambiente ---
${BASE_URL}                 http://localhost:8000/
${NAVEGADOR}                chromium
${MODO_HEADLESS}            ${True}
${TIMEOUT_PADRAO}           10s

# --- viewport: mobile por padrão (o app é mobile first); ATIVA_DESKTOP nas suítes que
# precisam do layout de tela grande ---
${VIEWPORT_MOBILE_LARGURA}    390
${VIEWPORT_MOBILE_ALTURA}     844
${VIEWPORT_DESKTOP_LARGURA}   1280
${VIEWPORT_DESKTOP_ALTURA}    800

# --- dados de teste ---
${PRODUTO_PADRAO}           Arroz
${PRODUTO_SECUNDARIO}       Feijão
${CATEGORIA_PADRAO}         mercearia
${UNIDADE_PADRAO}           un
${NOME_LISTA_PADRAO}        Minha Lista

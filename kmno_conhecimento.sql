-- ============================================================================
-- KMNO / Painel Financeiro — base de conhecimento (gerado em 15/12/2026)
-- Fonte: repo Lceve/painel-financeiro (CEREBRO.md, NOTAS-validacao-dfc, scripts,
-- edge-functions, vps-scripts, index.html). Nenhuma chave/segredo incluído.
-- ATENÇÃO: confirme o projeto Supabase pelo NOME/REF antes de rodar.
--   KMNO enedbeguahicctwwhpmb | Novah yppfzhptzcesmxiruaxk
--   RT jdifejativsnghfxxeqe   | Consolidado/dash ihekejwxdvipgldblskn
-- Idempotente: pode rodar mais de uma vez (recria os registros pela chave).
-- ============================================================================

create table if not exists public.kmno_conhecimento (
  id          bigint generated always as identity primary key,
  chave       text not null unique,          -- identificador estável p/ upsert
  categoria   text not null,                 -- empresa | infra | regra | aprendizado | pendencia | dre | tabela | script | decisao
  titulo      text not null,
  conteudo    text not null,
  empresa     text,                          -- KMNO | NOVAH | RT | GRUPO
  status      text default 'ativo',          -- ativo | resolvido | aberto | hipotese | obsoleto
  fonte       text,
  data_ref    date,
  tags        text[] default '{}',
  atualizado_em timestamptz default now()
);
create index if not exists kmno_conhecimento_cat_idx on public.kmno_conhecimento (categoria);
create index if not exists kmno_conhecimento_busca_idx on public.kmno_conhecimento
  using gin (to_tsvector('portuguese', titulo || ' ' || conteudo));

-- Só acesso por service_role (sem políticas = bloqueado p/ anon/authenticated)
alter table public.kmno_conhecimento enable row level security;

insert into public.kmno_conhecimento (chave, categoria, titulo, conteudo, empresa, status, fonte, data_ref, tags) values

-- ========================= EMPRESA / PESSOAS =========================
('pessoas','empresa','Quem é quem',
$$Lucas Ceve: responsável técnico 100% (dashboard + sync + VPS); toda mudança passa por ele. Camilli: também usa a ferramenta de IA no projeto. Edgar: dono, decisor de negócio, não mexe em código. Projetos dash/geral/lucas só são atualizados pelo Lucas.$$,
'GRUPO','ativo','CEREBRO.md','2026-10-14','{pessoas}'),

('empresas','empresa','Empresas do grupo',
$$3 empresas: KMNO Sports, RT Esportes e Eventos, NOVAH (ex-Blue Line, rebranding concluído 20/07/2026 — usar sempre NOVAH no código, nunca BLUELINE). Há categorias legadas com nome "Industrialização Blue Line".$$,
'GRUPO','ativo','CEREBRO.md','2026-07-20','{empresas,novah}'),

-- ========================= INFRA =========================
('stack','infra','Arquitetura geral',
$$Front: index.html único (~23k linhas), JS vanilla + Chart.js, GitHub Pages em dash.kmno.cloud (CNAME). Repo Lceve/painel-financeiro (username mudou de LMC404-lang p/ Lceve em 24/08/2026; GitHub redireciona; se algo quebrar, checar isso primeiro). Dados: Omie ERP (API) -> sync Node.js na VPS -> Supabase. Jan–Mai/2026 congelado de Excel; Jun/2026+ só Omie/Supabase (fonte única).$$,
'GRUPO','ativo','CEREBRO.md','2026-08-24','{stack,omie,supabase}'),

('supabase_projetos','infra','Projetos Supabase',
$$4 projetos: KMNO enedbeguahicctwwhpmb; Novah yppfzhptzcesmxiruaxk; RT jdifejativsnghfxxeqe; Consolidado/dashboard ihekejwxdvipgldblskn (tabelas dash_*). Origem por empresa usa tabelas omie_*. Sempre confirmar ref/nome antes de SQL — existem projetos parecidos (inclui o do Chat Levits).$$,
'GRUPO','ativo','CEREBRO.md / scripts/limpar-orfaos.js','2026-08-24','{supabase,refs}'),

('vps','infra','VPS e execução',
$$Hostinger Ubuntu 24.04, host srv1817879, usuário lucasadmin, todo comando com sudo. Sync em /root/omie-sync/ (omie-supabase-sync-KMNO, dashboard-sync, etc.). Faturador em /root/faturador (pm2 faturador-web, faturador.kmno.cloud). Outros serviços na VPS (confirmar VPS/processo antes de patch): etiquetas-novah, cadastro-web, faturador-web, chat-levits. GitHub Actions foram TODOS desativados em 24/08/2026 (duplicavam o cron e gastavam 90% dos minutos): a VPS é a única fonte de execução. Se parar de sincronizar, checar o cron da VPS primeiro.$$,
'GRUPO','ativo','CEREBRO.md','2026-08-24','{vps,cron,pm2}'),

('vps_dicas','infra','Dicas de shell na VPS',
$$sudo cd falha silenciosamente: usar sudo bash -c "cd /path && comando". Escrever arquivo: sudo tee /path > /dev/null com heredoc (redirect > roda sem root). Credenciais Omie KMNO: /root/omie-sync/omie-supabase-sync-KMNO/.env (OMIE_APP_KEY/OMIE_APP_SECRET sem sufixo _KMNO): sudo bash -c 'set -a; source <env>; set +a; <cmd>'. .env da Novah tem CRLF.$$,
'GRUPO','ativo','CEREBRO.md / scripts','2026-10-14','{vps,env}'),

('links','infra','Links úteis',
$$Repo https://github.com/Lceve/painel-financeiro | Dashboard https://dash.kmno.cloud (lceve.github.io/painel-financeiro ainda abre mas não é a fonte de verdade) | Faturador https://faturador.kmno.cloud (repo Lceve/faturador).$$,
'GRUPO','ativo','CEREBRO.md','2026-10-14','{links}'),

('deploy','infra','Fluxo de commit/versão',
$$checar.ps1: carimba BUILD_VERSAO no index.html (formato 1.<centena>.<resto> pelo nº do próximo commit + data/hora), roda checar-sintaxe.js (valida blocos <script>) e mostra diff. CRLF no disco x LF no repo: usar git diff --ignore-cr-at-eol index.html. Versão atual no código: 1.2.67 (15/10/2026). Ao commitar: git add CEREBRO.md index.html.$$,
'GRUPO','ativo','checar.ps1 / CEREBRO.md','2026-10-15','{deploy,git}'),

('edge_functions','infra','Edge Functions de acesso',
$$approve-access-request (15/10/2026): exige admin (profiles.role='admin'); aceita solicitacoes_acesso com status pendente/aprovado; cria usuário (senha temporária aleatória; se já existe, redefine a senha) + profile e só marca 'processado' no fim — se falhar no meio nada muda e dá pra repetir. approve-password-change: fluxo análogo p/ solicitacoes_troca_senha. Tabelas: solicitacoes_acesso, solicitacoes_troca_senha, profiles, acessos_log, dash_senha_pendente.$$,
'GRUPO','ativo','edge-functions/*','2026-10-15','{auth,edge-function}'),

-- ========================= REGRAS DE TRABALHO =========================
('regras_trabalho','regra','Regras de trabalho com a IA',
$$1) Mudança em mais de um local do index.html: pedir permissão antes. 2) Dúvida, por menor que seja: perguntar. 3) Dizer o que vai fazer antes. 4) Lucas valida tudo; nada vai a produção sem ele. 5) Não sugerir F5/Ctrl+Shift+R (último recurso). 6) Mudança no dashboard: entregar arquivo + resumo curto. 7) Comandos de VPS com sudo. 8) Fim de sessão com commit/decisão: atualizar CEREBRO.md. 9) Regra de negócio ANTES de código: não aplicar fix só porque o número bateu; confirmar com cadastro Omie/suporte/Lucas (24/08/2026: fix aplicado, revertido e retestado = retrabalho).$$,
'GRUPO','ativo','CEREBRO.md','2026-08-24','{regras,processo}'),

('decisao_recente_vence','regra','Decisão mais recente vence',
$$Quando houver decisões diferentes sobre o mesmo assunto em datas diferentes, vale a última data (percentual do faturamento, teto mensal, travas de reimpressão já mudaram várias vezes).$$,
'GRUPO','ativo','preferências do Lucas','2026-12-15','{regras}'),

-- ========================= APRENDIZADOS =========================
('ap_saldo_kmno','aprendizado','Saldo bancário KMNO inclui contas "RT"',
$$O bloco CAIXAS da planilha/dashboard da KMNO inclui contas físicas nomeadas "RT" (Brasil RT, Sicredi RT): são contas físicas da KMNO, NÃO uma seleção separada da empresa RT. Nunca tratar isoladamente.$$,
'KMNO','ativo','CEREBRO.md',null,'{saldo,caixa}'),

('ap_categorias','aprendizado','Categorias são dinâmicas',
$$Nomes de categoria vêm do Supabase em runtime, não são hardcoded: filtrar por cat.descricao no JS, nunca no arquivo estático.$$,
'GRUPO','ativo','CEREBRO.md',null,'{categorias}'),

('ap_tabelas_relatorio','aprendizado','Tabela certa para cada relatório',
$$DRE por Competência: dash_accounts_receivable / dash_accounts_payable (título, valor_documento, data de registro/emissão). DFC por Caixa: dash_financial_movements (baixa real, val_pago, data de pagamento) — tem duplicação por parcela/baixa, NUNCA usar para montar DRE. buildArvoreNativaDre é a fonte primária do DRE por Competência.$$,
'GRUPO','ativo','CEREBRO.md',null,'{dre,dfc,tabelas}'),

('ap_fallback_categoria','aprendizado','Fallback de categoria por cod_titulo',
$$Títulos com codigo_categoria nulo no Omie resolvem a categoria via cod_titulo batendo com dash_financial_movements (mecanismo legítimo desde 20/08/2026, não é bug). Some ao comparar duas queries se uma não aplicar o fallback.$$,
'GRUPO','ativo','CEREBRO.md','2026-08-20','{categorias,fallback}'),

('ap_nfe_entrada','aprendizado','NFe de ENTRADA nunca compõe o DRE por Competência',
$$Confirmado com o suporte Omie (24/08/2026): nota de compra (tipo_nf='0') não é imposto sobre venda e seu valor fica embutido no custo do estoque de forma interna do Omie (só replicável sincronizando o módulo de estoque — decisão do Lucas: não sincronizar). Nota de saída conta normalmente. NÃO tentar redirecionar imposto de nota de compra p/ outra conta do DRE (tentado e revertido em 24/08/2026).$$,
'GRUPO','ativo','CEREBRO.md','2026-08-24','{nfe,dre,impostos}'),

('ap_cmc_checkbox','aprendizado','CMC de remessa/produtos em serviço',
$$Na tela de gerar DRE do Omie ("Considerar o CMC das remessas" / "...produtos utilizados na prestação de serviços") a opção fica SEMPRE desmarcada nos relatórios de referência (confirmado pelo Lucas 24/08/2026). Não é causa de gap.$$,
'GRUPO','ativo','CEREBRO.md','2026-08-24','{cmc,omie}'),

('ap_data_entrada','aprendizado','data_entrada vs Data de Registro',
$$scripts/omie-check-entrada.js testa a hipótese de que data_entrada de ListarContasPagar/Receber = "Data de Registro" usada no DRE do Omie (dDtRegistro do ListarMovimentos). Títulos com data_registro nula caem no mês via fallback para data_emissao.$$,
'GRUPO','hipotese','scripts/omie-check-entrada.js',null,'{dre,datas}'),

('ap_omie_bloqueio','aprendizado','Omie bloqueou a chave em 25/09',
$$Consultar lançamento por lançamento (ConsultarContaPagar em massa) fez o Omie bloquear a chave em 25/09. Scripts de órfãos agora comparam só a listagem completa (ListarLancCC) com a base e usam amostra pequena. Evitar rajadas de chamadas.$$,
'GRUPO','ativo','scripts/omie-extrato-orfaos-check.js','2026-09-25','{omie,rate-limit}'),

('ap_cors','aprendizado','API Omie só via backend/VPS',
$$A API do Omie não pode ser chamada do index.html (CORS): sempre via VPS/backend.$$,
'GRUPO','ativo','CEREBRO.md',null,'{omie,cors}'),

-- ========================= DRE KMNO JUN/2026 =========================
('dre_resumo','dre','Validação DRE Competência KMNO Jun/2026 (24/08/2026)',
$$14 contas comparadas linha a linha vs pivot nativo do Omie. Bateu/resolvido: Impostos, Deduções de Receita, Outras Receitas, CMC das Vendas (+66), Despesas Variáveis, Recuperação Desp. Variáveis, Desp. Vendas/Marketing, Outros Tributos, Ativos. Em aberto: Receita Bruta +6.889,80 (nosso maior; sem causa); Custo dos Serviços Prestados -61.664,22 (sem causa); Desp. Pessoal -22.268,62 (explicado); Desp. Administrativas -2.523,14 (pista fraca); Desp. Financeiras +2.168,40 (sem causa). Não testado: Receitas Financeiras (178,33) e Outros Custos (0). Julho/2026, Novah e RT: zero validados.$$,
'KMNO','aberto','CEREBRO.md','2026-08-24','{dre,validacao}'),

('dre_impostos_fix','dre','Fix Impostos/Ativos (tipo_nf)',
$$Bug real em buildArvoreNativaDre (~linha 5810): imposto embutido de NFe caía sempre em Impostos sem checar tipo_nf. Corrigido: nfeRows ignora nota de entrada (tipo_nf='0'). Campo tipo_nf adicionado em omie_nfe (KMNO e Novah) e propagado p/ dash_nfe; falta fazer na RT. Commit 3bbf662.$$,
'GRUPO','resolvido','CEREBRO.md','2026-08-24','{dre,nfe,bug}'),

('dre_deducoes_fix','dre','Deduções de Receita — era cadastro no Omie',
$$Categoria "Serviços (Outras Facções)" (2.01.02; KMNO paga a Novah por facção) estava com Conta do DRE = (-) Deduções de Receita (1.01.03) em vez de Custo dos Serviços Prestados (1.21.02). Lucas corrigiu no Omie (24/08/2026) e sincronizou (sync-single.js categories --full + dashboard-sync). Efeito: R$33.636,15/mês saíram de Deduções p/ Custo dos Serviços.$$,
'KMNO','resolvido','CEREBRO.md','2026-08-24','{dre,categorias,omie}'),

('dre_pessoal','dre','Despesas com Pessoal — gap R$22.268,62 explicado',
$$Soma exata de 3 títulos "PJ Comercial" (fornecedores 10400274766, 10400274762, 10390862281) com data_registro NULA no Omie; caem em Jun via fallback para data_emissao, mas a Data de Registro real deve cair em Julho. Não corrigir: se resolve quando o Omie processar.$$,
'KMNO','resolvido','CEREBRO.md','2026-08-24','{dre,pessoal}'),

('dre_custo_servicos','dre','Custo dos Serviços Prestados — R$61.664,22 sem causa',
$$Hipóteses testadas e descartadas (24/08/2026): (1) redirecionar imposto de NFe de compra: errado, revertido; (2) CMC de remessa: checkbox desmarcada; (3) rateio de categoria: nenhum título rateado em Jun/2026; (4) duplicidade: achado real mas pequeno (R$2.274,42, taxas de cartão). Suporte Omie sugeriu que 1.21.02 pode incluir CMC contábil sobre consumo de estoque "quando ativado" (não testável: estoque não sincronizado). PRÓXIMO PASSO: levar o valor exato (R$61.664,22, Jun/2026, KMNO) ao suporte Omie perguntando o que compõe a conta além do título. Não testar mais hipóteses sem confirmação (regra #9).$$,
'KMNO','aberto','CEREBRO.md','2026-08-24','{dre,custo-servicos,omie-suporte}'),

('dre_admin_fin_rec','dre','Admin / Financeiras / Receita Bruta (pistas fracas)',
$$Desp. Administrativas -2.523,14: candidato é título R$25.456,23 "Cartão Corporativo" (fatura consolidada sem nº de documento; o Omie nativo pode quebrar por transação) — não confirmado. Desp. Financeiras +2.168,40: nosso valor é menos negativo (falta despesa); sem título na borda do mês; sem pista. Receita Bruta +6.889,80: sem duplicata, sem cancelado escondido, sem data nula; sem pista.$$,
'KMNO','hipotese','CEREBRO.md','2026-08-24','{dre}'),

-- ========================= PENDÊNCIAS =========================
('pend_rt_nfe','pendencia','RT — sync de NFe incompleto',
$$omie_nfe da RT nunca recebeu dt_cancelamento, denegada, dt_inutilizacao, tipo_nf (já existem em KMNO/Novah). O dashboard-sync dá erro a cada rodada p/ RT ("column omie_nfe.dt_cancelamento does not exist"), deixando dash_nfe da RT desatualizado; Impostos/DRE da RT provavelmente incompletos. Ação: rodar a migration + mapear os 4 campos em config/omie-tables.js do repo de sync da RT.$$,
'RT','aberto','CEREBRO.md','2026-08-24','{rt,nfe,sync}'),

('pend_dre_cmc','pendencia','Card DRE por CMC (KMNO)',
$$Tela própria que replica a cascata do "Resumo (Grupo, R$)" trocando CMV por CMC (qtd vendida × custo unitário). Decisões: estrutura p/ 3 empresas, só KMNO agora; Supabase com resumo mensal agregado (sem drill-down por produto); sync diário em /root/omie-sync/omie-supabase-sync-KMNO; CMC usa a data de cada venda. Reaproveitar buildResumoCategoriasMes (substituir cmv por cmc e recalcular a cascata). API: ListarPosEstoque (/api/v1/estoque/consulta/, nCMC e nSaldo, filtro codigo_local_estoque=10334036177 + cExibeTodos="S", ~9.602 produtos/~193 páginas de 50) e ListarPedidos (/api/v1/produtos/pedido/, produto.codigo + produto.quantidade, infoCadastro.faturado="S"; Jun/2026: 489 pedidos, 456 faturados, 536 produtos). Descartado: ObterResumoProdutos. Exceção: produtos 307209-0-UNICO e 307210-0-UNICO (PATCH KIMONO BORDADO, vendido por milheiro de pontos) fora do cálculo. Pendente: desenhar tabela, escrever sync, validar Jun/2026 contra PosicaoEstoque, construir tela. Tabelas já referenciadas no código: dash_cmc_vendas_oficial, dash_estoque_cmc_vendas, dash_cmv_produtos.$$,
'KMNO','aberto','CEREBRO.md / index.html','2026-10-14','{cmc,dre,estoque}'),

('pend_faturador','decisao','Faturador saiu do dashboard (14/10/2026)',
$$Aba removida do dashboard (view, menu admin, switchView, cliente supabaseKmno). Agora é serviço próprio faturador.kmno.cloud (repo Lceve/faturador, /root/faturador, pm2 faturador-web). Robô antigo faturador-auto-diario.js (cron 40 */3 * * *) DESLIGADO em 14/10/2026 (backup do crontab em /root/crontab.bak-14-10). Regra de preço agora = percentual do valor dos pedidos, editável na tela do faturador (a tabela de preços do categorizador e o agendamento Seg–Qui são obsoletos).$$,
'KMNO','resolvido','CEREBRO.md','2026-10-14','{faturador}'),

('pend_menores','pendencia','Pendências menores',
$$(1) migration_metas.sql: execução não confirmada. (2) "index (teste).html" órfão no repo: decidir remover ou restaurar. (3) 10 pares de títulos duplicados em "Industrialização Blue Line" (mesmo documento, valores diferentes, um com Data de Registro e outro sem): R$2.838,88/mês, investigar num dia dedicado.$$,
'GRUPO','aberto','CEREBRO.md',null,'{limpeza}'),

-- ========================= DFC / CAIXA RT =========================
('rt_caixa_sem_titulo','dre','RT — caixa sem título (jan–abr/2026)',
$$dash_current_account_transactions entrou no dashboard-sync (consolidado). RLS estava sem política de SELECT nas 3 empresas (corrigido; mesmo gotcha de RLS já documentado). index.html: extraCaixaSemTituloRT soma lançamentos do extrato sem cod_titulo, só RT e dt_lanc < 01/05/2026. Testado: jan/fev/abr batem (exato ou quase); março melhora mas não fecha; maio correto sem a soma (corte evita inflar maio). Resíduo pequeno em maio não explicado — possível característica do dedupFinancialMovements (dedup por cod_titulo+natureza com várias baixas), compartilhado com KMNO/Novah. Não investigado a fundo.$$,
'RT','aberto','CEREBRO.md (Adendo 2)','2026-10-14','{rt,dfc,caixa}'),

('dfc_notas','dre','Notas de validação do DFC (13/07/2026)',
$$Ver NOTAS-validacao-dfc-2026-07-13.md no repo (validação do DFC por caixa). Conteúdo detalhado vive lá.$$,
'GRUPO','ativo','NOTAS-validacao-dfc-2026-07-13.md','2026-07-13','{dfc}'),

-- ========================= TABELAS =========================
('tabelas_consolidado','tabela','Tabelas do consolidado (dash_*) usadas pelo dashboard',
$$Financeiro: dash_financial_movements, dash_accounts_receivable, dash_accounts_payable, dash_accounts_payable_categorias, dash_categories, dash_current_account_transactions, dash_contas_correntes, dash_saldo_bancario_mensal, dash_nfe. Orçamento: dash_orcamento_realizado, dash_orcamento_realizado_categoria, dash_metas. Comercial: dash_orders, dash_order_items, dash_products, dash_clients, dash_vendedores, dash_pecas_faturadas, dash_faturamento_unidades. Custos: dash_cmc_vendas_oficial, dash_estoque_cmc_vendas, dash_cmv_produtos. Manuais: dash_indicadores_manuais (+_log), dash_linhas_manuais, dash_notas, dash_cartoes_receber (+_log), dash_financiamentos_parcelas. Acesso: profiles, solicitacoes_acesso, solicitacoes_troca_senha, dash_senha_pendente, acessos_log. Colunas empresa_id = KMNO|NOVAH|RT.$$,
'GRUPO','ativo','index.html (grep)','2026-12-15','{tabelas,dash}'),

('tabelas_origem','tabela','Tabelas de origem por empresa (omie_*)',
$$omie_financial_movements, omie_accounts_payable, omie_accounts_receivable, omie_*_categorias, omie_categories, omie_current_account_transactions (cod_lanc), omie_nfe. O dashboard-sync faz só UPSERT: o que é apagado na origem fica sobrando no consolidado (órfãos).$$,
'GRUPO','ativo','scripts/*','2026-12-15','{tabelas,omie}'),

('pecas_faturadas','tabela','Sync de Peças Faturadas',
$$vps-scripts/sync-pecas-faturadas.js (15/10/2026, substitui /tmp/sync_pecas_faturadas.js manual): lê ListarPedidos do Omie, pega só pedidos faturados (dFat), classifica por nome do produto e grava por empresa/mês/produto em dash_pecas_faturadas (consolidado). Cada mês é REESCRITO (apaga e grava) só depois da busca terminar sem erro. Uso: node sync-pecas-faturadas.js EMPRESA /caminho/.env [AAAA-MM-de] [AAAA-MM-ate] (padrão: mês anterior + atual; cron diário). Env: OMIE_APP_KEY, OMIE_APP_SECRET, DASHBOARD_SUPABASE_URL, DASHBOARD_SUPABASE_SERVICE_ROLE_KEY.$$,
'GRUPO','ativo','vps-scripts/sync-pecas-faturadas.js','2026-10-15','{pecas,sync,cron}'),

-- ========================= SCRIPTS =========================
('scripts_orfaos','script','Fluxo de órfãos (títulos apagados no Omie)',
$$omie-orfaos-check.js <ref> [amostra=5] [--receber]: candidatos a órfão em omie_accounts_payable/receivable; gera orfaos-<ref>.csv. omie-extrato-orfaos-check.js <ref>: o mesmo p/ lançamentos de conta corrente (só listagem completa). orfaos-por-fornecedor.js <ref>: agrupa por fornecedor. consolidado-orfaos-check.js: acha em dash_* o que não existe mais em omie_* (gera consolidado-orfaos.csv). limpar-orfaos.js <KMNO|NOVAH|RT> <csv> [--apagar] [--extrato|--receber]: sem --apagar só mostra; com --apagar faz BACKUP JSON e apaga da origem e do consolidado; --restaurar <backup.json> devolve. Todos os checks só LEEM. Rodar na pasta do sync (precisa do .env).$$,
'GRUPO','ativo','scripts/','2026-09-25','{orfaos,limpeza}'),

('scripts_dre','script','Scripts de conferência do DRE',
$$omie-dre-check.js <AAAA-MM> <cats> [ids]: quais títulos o DRE nativo conta no mês/categoria vs dashboard. omie-dre-conta.js <AAAA-MM> <dre1,dre2> "<id:cat:valor|...>": compara contas do DRE (codigo_dre, ex 2.11.01) por categoria e título (pares vêm de snippet de console do dashboard). omie-extrato-conta.js <EMPRESA> <AAAA-MM> <dre>: extrato sem título (EXTR/EXTP) por categoria, via ListarLancCC. omie-realizado-check.js <AAAA> <mes_ini> <mes_fim>: ListarOrcamentos (Realizado) vs dash_orcamento_realizado (Prova Real). Todos só LEEM.$$,
'GRUPO','ativo','scripts/','2026-09-25','{dre,omie,conferencia}')

on conflict (chave) do update set
  categoria = excluded.categoria, titulo = excluded.titulo, conteudo = excluded.conteudo,
  empresa = excluded.empresa, status = excluded.status, fonte = excluded.fonte,
  data_ref = excluded.data_ref, tags = excluded.tags, atualizado_em = now();

-- ============================================================================
-- PARTE 2 — regras de negócio extraídas dos comentários do index.html
-- (126 blocos FIX/NOTA/BUG/IMPORTANTE lidos; datas = data do fix no código)
-- ============================================================================
insert into public.kmno_conhecimento (chave, categoria, titulo, conteudo, empresa, status, fonte, data_ref, tags) values

('ui_telas','dre','Telas do dashboard',
$$Views: DRE por Caixa (viewDfcArvore), DRE por Competência (viewDfcArvoreCopia), DRE por CMV/CMC (viewDreCmc), Impostos e Análises, Saídas e Entradas x Peças Faturadas, Indicadores, Saldo dos Bancos, Comercial, Ciclo Financeiro, Projeção/Tendência/Metas, Validação de Categorias, Financiamentos & Inadimplência. Menu lateral fixo (27/08/2026): o item da tela ativa vira "BI - Principal" e volta ao menu. Seletor global de empresas no topo (selectedCompanyKeys) e De/Até (limitado ao último mês fechado; monthEnd é EXCLUSIVO = 1º dia do mês seguinte). Indicadores: só KMNO (31/08/2026); PMR/PMP "Real" automáticos e consolidados (15/09/2026), "Meta" manual. Bloco de Notas privado por usuário (dash_notas, RLS auth.uid()=user_id; empresa RT/KMNO/NOVAH/TODAS). Recuperação de senha: sessão "pendente" exige nova senha (28/09/2026; barreira de interface, a proteção real é MFA).$$,
'GRUPO','ativo','index.html','2026-10-15','{telas,ui}'),

('dados_congelado_vivo','regra','Congelado (Jan–Mai) x ao vivo (Jun+)',
$$Meses < 01/06/2026 (EXCEL_CONGELADO_ATE, SB_CORTE_DATA) vêm de constantes congeladas do Excel; Jun/2026+ vêm do Omie/Supabase. Congelado não existe por combinação parcial de empresas (2 de 3 selecionadas = "-----") nem para RT na maioria dos cards. Saldo bancário RT: null antes de 01/07/2026 (guarda em valorBanco/valorBancoFim). Cache do navegador: IndexedDB com TTL 24h, "fresco" 2 min, revalidação com atraso de 3s; ?cache=0 desliga, ?sbmaster=0 desliga o master, ?medir=1 mede render. Paginação sbPaged de 10.000 linhas com ORDER BY (25/09/2026: sem ORDER BY as páginas paralelas repetiam/pulavam linhas — extrato 10552432505 R$25.456,23 vinha em dobro).$$,
'GRUPO','ativo','index.html','2026-10-15','{congelado,cache,paginacao}'),

('dre_competencia_arvore','dre','DRE por Competência lê da árvore nativa (20/08/2026)',
$$Pedido do Lucas: "100% igual ao Omie, centavo a centavo". O Resumo (Grupo, R$) deixou o motor próprio (prefixos hardcoded herdados do Excel) e passou a ler buildArvoreNativaDre/buildResumoCompetenciaViaArvoreNativa (agrupa por codigo_dre real). Mapeamento: 1.01.01 Receita Bruta | 1.01.02 Impostos | 1.01.03 Deduções | 1.11.01 Outras Receitas | 1.11.02 Receitas Financeiras | 1.21.01 CMC das Vendas | 1.21.02 Custo dos Serviços | 1.21.03 Outros Custos | 2.01.01 Despesas Variáveis | 2.01.02 Recuperação Desp. Variáveis | 2.11.01 Pessoal | 2.11.02 Administrativas | 2.11.03 Financeiras | 2.11.04 Vendas/Marketing | 2.11.05 Outros Tributos | 3.01.01+3.01.02 Investimentos/Ativos. Corrida de carregamento: o Resumo espera a árvore carregar antes de desenhar. Grupo agora respeita o seletor (lista de empresas); RT entra no Grupo desde 10/09/2026. "Tudo precisa bater com o card Resumo" (10/09/2026): Evolução Mensal, Meta e Resumo usam a mesma fonte.$$,
'GRUPO','ativo','index.html','2026-09-10','{dre,competencia,arvore-nativa}'),

('dre_cmc_oficial','dre','CMC das Vendas: valor oficial manual (26/08/2026)',
$$"01. Custo Médio (CMC) das Vendas" do Omie nunca é título categorizado: é custo médio de compra × quantidade vendida por produto (no CSV nativo, 1.304 linhas de Jun/KMNO vêm com categoria "N/D"). Suporte Omie: a API MovimentoEstoque só devolve o CMC ATUAL do produto, não o da época da venda, então histórico não é recalculável via API. Por isso o mês fechado usa dash_cmc_vendas_oficial (informado manualmente a partir do DRE nativo) com prioridade sobre o cálculo ao vivo (somaCmcVendasPeriodo / cmcVendasPorEmpresaCache). Gap vs pivot nativo validado em 0,1% em 17/07/2026.$$,
'KMNO','ativo','index.html','2026-08-26','{cmc,dre}'),

('dre_data_competencia','dre','Regra de data da competência (28/08/2026, suporte Omie)',
$$Competência usa Data de Registro. Prioridade nos títulos A PAGAR: registro real (dash_financial_movements.dt_registro) > data_registro do título > emissão (se PAGO ou com nota fiscal) > exclui. Nos A RECEBER usa só a versão suave (registro real, senão emissão, sem excluir), porque não existe status "PAGO" em recebíveis (é "RECEBIDO") e a regra completa derrubava a Receita Bruta KMNO de ~R$920k p/ R$855k. data_registro não vem em ListarContasPagar/Receber, só via ListarMovimentos (dDtRegistro); 586 de 9.437 títulos (6,2%, R$852.838,71) têm registro divergente da emissão. Tentativa de fallback via fmRegistroFallback (25/08) NÃO aplicada: ajudava Desp. Administrativas (gap 2.464→730) mas piorava Custo de Serviços (Tecido Trançado/Ripstop sem registro em financial_movements).$$,
'GRUPO','ativo','index.html','2026-08-28','{dre,datas,competencia}'),

('dre_rateio','dre','Rateio de categoria (títulos em 2+ categorias)',
$$Título rateado vem do Omie com codigo_categoria=null; ListarMovimentos não devolve o rateio (grava 1 categoria arbitrária: R$25.185 caíam em 2.15.93 quando eram 14 categorias). Usa-se o rateio do lado Contas a Pagar (dash_accounts_payable_categorias, valor de cada entrada, não recalcular por %). Na árvore nativa também (28/08/2026): sem isso o título 10584565139 (Gripa Textil, NFe 000001934, R$2.063,86) ia inteiro p/ Tecido Sarja quando o real é 40,69% Sarja + 59,31% Trançado. ATENÇÃO (15/09/2026): dash_accounts_payable_categorias tem duplicação em ≥224 títulos (percentuais >100%; R$2.396.802,18 de distorção potencial); nesses casos NÃO ratear, cai no fallback de 1 categoria. Em modo Competência o rateio vale; no Caixa usa o rateio do payable.$$,
'GRUPO','ativo','index.html','2026-09-15','{rateio,categorias,dre}'),

('dre_exclusoes_kmno','regra','Exclusões específicas KMNO / Novah / RT',
$$KMNO: (a) categoria 1.04.96 "Importação de Receitas Gatways (Não entra DRE)" é reconciliação de gateway, flag nao_exibir nunca marcada; explicava 32–70% do gap mensal de Faturamento vs Omie; excluída. (b) título isolado MercadoPago codigo_lancamento_omie 10554331681 (R$14.000, categoria 1.01.02 errada) excluído por ID. (c) ICMS resíduo: categoria 2.06.07 a partir de 01/04/2026 excluída (valores R$73–82k/mês, nota de 14/07). (d) cliente placeholder "KMNO PREVISAO" (10550353479; R$420.000 em Jun+Jul, 28 títulos de R$15.000) excluído do Caixa/Adiantamento. Novah: cliente 2074008888 "(PREVISAO) GB" (Gracie Barra) é placeholder, inflava Receita Bruta em R$531.917/mês (Jun/2026); excluir só ele — NÃO a lista isClientePrevisao() inteira (cliente 2074032429 "KMNO (PREVISÃO)" já tinha exceção de 17/07/2026). RT: intercompany "KMNO SPORTS" CONTA na Receita Bruta (decisão do Lucas 03/09/2026, "conta tbm"); deixa Jun/RT R$7.985,67 acima do nativo — diferença aceita, não é bug. CATEGORIAS_SEM_CONTA_DRE: Simples Nacional Parcelado, Parcelamento ICMS, Venda de Ativos, Remessa Industrialização, Máquinas e Equipamentos. Duplicados conhecidos: DRE_NATIVO_DUPLICADOS_CONHECIDOS_IDS.$$,
'GRUPO','ativo','index.html','2026-09-03','{exclusoes,placeholder,intercompany}'),

('dre_impostos_regras','dre','Regras de Impostos',
$$Fundo Social FUMDES (2.06.04) é tributo real e soma na conta Impostos junto com os outros 4 (ICMS, DIFAL, PIS/COFINS...). "Fundo Social" (2.06.06, sem FUMDES) NÃO é dedução: codigo_dre 2.11.05 "Outros Tributos" (despesa operacional), linha própria (buildBlocoOutrosTributosKMNO). Imposto de NFe de SAÍDA (tipo_nf='1') vai p/ Impostos; entrada (tipo_nf='0') nunca; nota sem tipo_nf (dado antigo / RT) mantém o comportamento antigo (Impostos). Tentativa de 24/08 de redirecionar imposto de compra p/ o codigo_dre da categoria quebrou Ativos (R$5.218,58→6.100,96) e foi revertida em 25/08. Estimativa Lucro Presumido KMNO (KMNO_IMPOSTOS_TAXAS): base 8%, IRPJ 15%, adicional IRPJ 10% sobre excedente de R$20.000, CSLL 9%, PIS 0,65%, COFINS 3%, DIFAL 2%, ICMS 3%. Depreciação: KMNO 1%, NOVAH 1%, RT 0% (só no DRE por Competência, não é caixa). Impostos segue o seletor de empresa (08/09/2026); a view Impostos clona 1 bloco por empresa selecionada.$$,
'GRUPO','ativo','index.html','2026-09-08','{impostos,nfe,depreciacao}'),

('dfc_caixa_regras','dre','DRE por Caixa — regras',
$$DFC = data do PAGAMENTO; DRE = data do REGISTRO (confirmado 04/08). Contas virtuais do Omie (fluxo_caixa=false, ex: Adiantamento de Cliente, Antecipação de Recebíveis) são excluídas só no lado de DESPESA (natureza='P'; fechou Despesa Novah Jun em 99,9998%); no RECEBIMENTO contam (financeiro confirmou 28/08: o Caixa considera a data de crédito/previsão; gateways Mercado Pago, PagALeve, RedeCard, Omie.CASH contam assim que registrados). Categoria 2.01.01 (Industrialização Blue Line / "Serviços Novah (Facção)", intercompany KMNO→Novah) tem dt_pagamento travada em datas antigas no Omie (204 títulos PAGO R$105.613,86 sumiam do Caixa em Jun): nessa categoria usa dt_registro/emissão mesmo no Caixa. Adiantamento de Clientes (1.04.01, KMNO, R$1,3–1,4mi/mês) NÃO é faturamento: vai para "Recebimentos Empréstimos". Recebimento de Empréstimos já está no "Receitas Realizadas" oficial: descontar para não contar 2x (14/08). Linha "(+/-) Transferências e Ajustes de Saldo" escondida nas 3 empresas mas o cálculo segue alimentando o "(=) Saldo CAIXA". Para meses fechados usa o Realizado oficial por categoria (dash_orcamento_realizado_categoria; só códigos FOLHA de 3 segmentos, senão conta subtotal em dobro). receitas_realizado oficial é CAIXA — só usar com modo==='caixa', nunca em Competência (KMNO Jun/26: R$596k caixa vs R$899.515,89 competência).$$,
'GRUPO','ativo','index.html','2026-10-14','{dfc,caixa,gateway,adiantamento}'),

('dfc_origens','aprendizado','Origens de movimento e dedup (omie_financial_movements)',
$$ListarMovimentos pode devolver 2 linhas para o mesmo dinheiro: o título (origem VENR/COMP/MANP/MANR...) e a baixa real (BAXR/BAXP/EXTR/EXTP/TRAR/TRAP) com cod_titulo, natureza, val_pago e dt_pagamento idênticos. Suporte Omie: nem todo MANP/MANR tem baixa garantida, então deduplica-se pelo conteúdo (dedupFinancialMovements), não pela origem. ORIGENS_BAIXA_REAL = BAXR, BAXP, EXTR, EXTP, APBR, APBP, APIR (11/08/2026: cartão/RedeCard sem APBR/APBP/APIR dobrava valores). ORIGENS_TRANSFERENCIA = TRAR, TRAP. Extrato sem título: ListarLancCC NUNCA devolve nCodTitulo (bug de 20/07/2026 que duplicou R$16mi KMNO + R$2,9mi Novah + R$645k RT); usa-se WHITELIST de origens sem título (EXTR/EXTP); ADVP e TRAP/TRAR têm codigo_dre NULL (inofensivos). Nova origem desconhecida fica de FORA (melhor subestimar que duplicar). Dedup por cod_lanc antes de somar (04/09/2026: Julho mostrava R$17.685 em vez de R$8.842,35; causa raiz não confirmada).$$,
'GRUPO','ativo','index.html','2026-09-25','{origens,dedup,extrato}'),

('transferencias','regra','Transferência entre contas e contas de investimento',
$$cat.transferencia nunca vem preenchido no cadastro (confirmado nas 3 empresas): "Transferência entre contas" é detectada por NOME/código (RT 2.05.98; KMNO 1.04.04 e 2.05.91; Novah 1.02.96 e 2.08.93) e excluída do rollback bancário, Prova Real e DFC nativo (31/08/2026). 2.05.91/2.05.92 saíram da lista em 25/09/2026 (confirmado Lucas). Exclusão de conta de investimento só na KMNO (CONTAS_INVESTIMENTO_COD_CC; inclui "SMART ONLINE"); RT PRECISA de COTAS SICREDI incluída (excluir quebrava Jul/Ago em R$500/R$600). Transferências externas à soma (Previsão-RedeCard/maquininhas/gateways/BTG): TRAR−TRAP das contas da soma explica a diferença (Jun/KMNO R$298.839) — transferenciasExternasMes. Bancos usam saldo OFICIAL do dia 1 em dash_saldo_bancario_mensal (sync-saldo-mensal.js nos 3 repos, 1x/mês), não rollback do extrato (que dava 5x o saldo em Omie.CASH e Sicredi Novah).$$,
'GRUPO','ativo','index.html','2026-09-25','{transferencia,bancos,investimento}'),

('prova_real','dre','Prova Real (conferência de saldo)',
$$Reescrita em 03/09/2026: Saldo Inicial/Real = saldoBancarioMensalTotalEmpresa (dash_saldo_bancario_mensal); Entradas/Saídas = dash_orcamento_realizado (receitas_realizado/despesas_realizado) — bate EXATO com o nativo do Omie nas 3 empresas (Jun/Jul/Ago) e já inclui Adiantamento de Clientes. Sem linha para o mês corrente (propositalmente em branco, pedido Lucas). Segue o seletor De/Até (15/10/2026); o saldo inicial de cada mês é calculado pelo próprio mês. Omie.CASH/gateways e transferências externas somam via transferenciasExternasMes (25/09/2026). Omie não conta transferência como entrada/saída.$$,
'GRUPO','ativo','index.html','2026-10-15','{prova-real,saldo}'),

('resumo_grupo_estrutura','dre','Resumo (Grupo, R$) — fórmulas e estrutura',
$$CMV = Mão de Obra + Serviço + Insumos, ANTES da margem (mão de obra de produção — Acabamento/Corte/Rash/Costura Kimono/Bordado/Sublimação/Desp. Pessoal Indústria — entra no CMV; era descontada depois, bug de 11/08). CMV sem Royalties (CMV Jan/KMNO = R$264.415,46; Royalties R$14.700,69 à parte). EBITDA = Margem − Custo ADM Indústria − Despesas Comerciais; Custo ADM = ADM + Dep. Pessoal ADM + Pró-Labore; Despesas Comerciais = Comerciais + Frete + Dep. Comercial; Depreciação sai (não é caixa). Pró-Labore e INSS (2.03.06) têm linha própria (Dep. ADM). "Outros (Refis)" inclui Simples Nacional Parcelado (2.06.06) e Parcelamento ICMS (2.06.07). Receitas Financeiras = código 1.02. (exclui empréstimos/transferências); Despesas Financeiras = 2.05. (exclui 2.05.03 Pagamento de Empréstimos e 2.05.98 Transferência). Mapeamento por código nativo (meses ao vivo): NOVAH 2.03 Dep.Pessoal ADM, 2.04 Desp. Adm, 2.19 PJ Terceiros ADM; KMNO 2.03 Dep.Pessoal ADM, 2.04+2.17 Desp. Adm; RT 2.03 (exceto 2.03.98 = Pró-Labore) e 2.04. RT: sem Royalties, sem Despesas Comerciais, sem "Custo Mão de Obra" (removidos 17/08). KMNO não tem mão de obra própria: "Custo de Serviços" = Industrialização Blue Line + Serviços (Outras facções). AV% mensal = % sobre o Faturamento/Recebimento do mesmo mês. Escopo histórico do Grupo congelado: KMNO+NOVAH (RT entra a partir de 10/09/2026). Empréstimos da KMNO ficam fora do Saldo Líquido por pedido explícito (10/08); há linha "Saldo de Caixa" com Recebimentos/Pagamentos de Empréstimos. RT: Pagamento de Empréstimos 2.05.03 = R$97.500 em 15 parcelas.$$,
'GRUPO','ativo','index.html','2026-09-10','{resumo,ebitda,cmv}'),

('waterfall_grupo_dfc','dre','Waterfall Grupo DFC (réplica do Excel)',
$$Réplica linha a linha do Excel "DRE 2026 KMNO e NOVAH 28.06.xlsx" (abas Grupo DFC, KMNO DFC (caixa), NOVAH DFC (caixa)), mapeamento categoria→grupo extraído em 21/07/2026, só KMNO e NOVAH. Categoria sem match: receita → "Receita (Recebimento)", despesa → "Não Classificado" (nunca descartada). Limitações: match por NOME (não código); termos genéricos de folha (FGTS, INSS, Férias, 13º, Horas Extras, Assiduidade) ficam só em Despesas ADM; "RICARDO" aparece em Pró-labore e em Distribuição de Lucros (2 categorias, mesmo nome) — cai tudo em Despesas ADM até diferenciar por código. Custo de Serviços KMNO Jan = R$184.643,50. Capex = árvore 2.07 (2.07.01–05, 2.07.99) exceto Comunicação/Consórcio/Manutenção; Refis por empresa: KMNO 2.14.95/2.14.98/2.14.99, RT 2.06.06/2.06.07; Novah sem parcelamentos (confirmado 14/07/2026). Gráfico Capex/Refis usa a mesma engine do Resumo desde 02/09/2026. Desvio conhecido: Mar/Abr/Mai da KMNO com inconsistência entre fontes (nota ~linha 20244 do index.html).$$,
'GRUPO','ativo','index.html','2026-09-02','{waterfall,capex,refis,excel}'),

('previsao_placeholder','regra','Clientes placeholder de PREVISÃO e RedeCard',
$$Existem clientes fictícios de previsão (PREVISAO_CODIGOS_CLIENTE_POR_EMPRESA / isClientePrevisao()): KMNO PREVISAO 10550353479; "KMNO (PREVISÃO)" 2074032429; "(PREVISAO) GB" 2074008888 (Novah). Não são venda real. RedeCard NÃO entra em CONTAS_EXCLUIR_PMR/PMP (comentário IMPORTANTE ~linha 11871); REDECARD_CODIGO_CLIENTE_POR_EMPRESA mapeia o cliente RedeCard por empresa. Cartões a receber: dash_cartoes_receber (+_log).$$,
'GRUPO','ativo','index.html','2026-09-03','{previsao,redecard,pmr}'),

('performance','infra','Performance e cache do dashboard (out/2026)',
$$Cache de dados no IndexedDB com conferência em 2º plano (3s), cache de cálculo por passada de render, "DRE por Competência" (~8s) só renderiza com a tela aberta, Prova Real segue De/Até, "Até" limitado ao último mês fechado, versão semântica 1.<centena>.<resto> pelo nº de commits (ex.: 1.2.67). Tabelas >1.000 linhas exigem paginação (Supabase corta silenciosamente em 1000; Jun/Novah Despesas Diretoria sumia por isso, 11/08/2026).$$,
'GRUPO','ativo','index.html / git log','2026-10-15','{performance,paginacao}'),

('historico_commits','decisao','Últimos commits relevantes',
$$787f953 sync de peças faturadas (VPS, cron diário); c423185 aprovação com status controlado pela Edge Function e retry seguro; 65d97d9 Prova Real segue De/Até, favicon, título Bancos, limpeza de código morto; 4c26413 RT entra no Recebimento do Grupo (DRE por Caixa); 08ce385/bb06c7e cache no navegador (IndexedDB); 52e5fcf páginas de 10.000 linhas no sbPaged; b21d20a versão pelo nº de commits; 134c339 seletor De/Até limitado ao último mês fechado.$$,
'GRUPO','ativo','git log','2026-10-15','{commits}')

on conflict (chave) do update set
  categoria = excluded.categoria, titulo = excluded.titulo, conteudo = excluded.conteudo,
  empresa = excluded.empresa, status = excluded.status, fonte = excluded.fonte,
  data_ref = excluded.data_ref, tags = excluded.tags, atualizado_em = now();

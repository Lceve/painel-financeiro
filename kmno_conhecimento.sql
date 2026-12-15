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

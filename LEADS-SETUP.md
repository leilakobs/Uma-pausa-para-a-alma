# Captura de Leads — Adventos "Uma pausa para a Alma"

Página de captura dos DOIS Adventos + base Supabase + deploy Netlify.
Contas em **leilakobs@gmail.com** — vão servir de suporte para projetos futuros.

> ⚠️ **REGRA DA LEILA (28/11) — LEIA PRIMEIRO**
>
> O link divulgado em **TODOS** os lugares (descrições dos vídeos, Linktree,
> redes sociais) é o link **DA PÁGINA DE CAPTURA no Netlify — NUNCA a URL
> direta do PDF** do ebook nem de nenhum outro arquivo.
>
> A pessoa chega na página, deixa o lead (nome, WhatsApp, pedido de oração
> opcional) e **SÓ ENTÃO** tem acesso ao ebook. O download dos PDFs é
> restrito ao pós-formulário; nenhum link direto de PDF pode ser divulgado
> publicamente.
>
> Para reforçar: a pasta tem `robots.txt` e `_headers` (Netlify) marcando os
> PDFs como `noindex` — eles não devem aparecer em buscadores. A página em si
> (`index.html`) não tem nenhum link de PDF fora da área de sucesso do
> formulário.

## O que a página oferece (os dois Adventos, gratuitos)

1. **PRINCIPAL — focado nas senhoras (público 55+):** ebook **"A Caminho de
   Belém"** — 25 devocionais de Natal para adultos (78 pp, letra grande).
   Arquivo: `ebook-a-caminho-de-belem.pdf`.
   > NOTA: este ebook ainda será readaptado para a identidade minimalista
   > quando a Leila mandar as referências adultas. A troca depois é só
   > substituir o arquivo `ebook-a-caminho-de-belem.pdf` nesta pasta e
   > republicar — o nome do arquivo não muda.
2. **FAMÍLIA:** imprimível **"Advento em Família"** — 34 pp A4 com figuras,
   25 cartões de missão + Cartinha para Jesus. Arquivo:
   `advento-em-familia-imprimivel.pdf`.

## Estrutura do projeto

```
captura-leads/                          ← fonte local (o repositório espelha esta estrutura)
├── index.html                          ← HOMEPAGE do canal (raiz do site)
├── advento/
│   ├── index.html                      ← página de captura do Advento (HTML + CSS + JS em um só arquivo)
│   ├── fonts/                          ← Caveat + Patrick Hand (OFL, auto-hospedadas)
│   │   ├── Caveat.ttf
│   │   └── PatrickHand-Regular.ttf
│   ├── ebook-a-caminho-de-belem.pdf    ← devocional adultos (78 pp)
│   └── advento-em-familia-imprimivel.pdf ← imprimível família (34 pp)
├── leads.sql                           ← schema da tabela `leads`
├── robots.txt                          ← PDFs fora de buscadores
├── _headers                            ← Netlify: PDFs com noindex
└── LEADS-SETUP.md                      ← este documento
```

### Fluxo da página

1. Visitante lê o apelo do Advento e os dois materiais.
2. Preenche **Nome** e **WhatsApp** (obrigatórios) + **Pedido de oração**
   (opcional: "Escreva o nome de alguém para colocarmos em oração").
3. Validação no navegador: nome com 2+ letras; telefone com DDD, 10 ou 11
   dígitos (máscara `(00) 00000-0000` enquanto digita).
4. Ao enviar, o JS grava o lead na tabela `leads` do Supabase
   (`origem = 'pagina-advento'`).
5. Só depois de salvo, a página mostra os **dois botões de download**.
6. Se o Supabase ainda não estiver configurado (chaves placeholder), o
   formulário mostra "Esta página ainda está em configuração" e NÃO libera
   os downloads — de propósito, para não perder leads.

### Identidade visual

Segue `ebook-advento/design-system.md`: minimalista, fundo branco e limpo,
letra manuscrita (Caveat nos títulos, Patrick Hand nos rótulos), pêssego /
dourado / roxo escuro, estrelinhas douradas ✦, presépio em SVG original.
Evangélico, só Bíblia — sem Missa, santos ou Papai Noel.

## Schema — tabela `leads` (arquivo `leads.sql`)

| Coluna | Tipo | Obs |
|---|---|---|
| `id` | bigint (identity, PK) | automático |
| `nome` | text NOT NULL | nome completo |
| `whatsapp` | text NOT NULL | só dígitos, com DDD. Ex.: `46999880922` |
| `pedido_oracao` | text (nullable) | nome de alguém para oração |
| `origem` | text, default `'pagina-advento'` | identifica a página |
| `created_at` | timestamptz, default `now()` | automático |

Segurança (RLS ativado): política de `INSERT` para o papel `anon`
(qualquer visitante pode salvar o próprio lead); **nenhuma política de
`SELECT` para `anon`** — os leads só são lidos no painel do Supabase pela
Leila (usuário autenticado). Nunca use a chave `service_role` na página.

## Passo a passo — Supabase (a fazer no navegador)

1. **Criar a conta:** https://supabase.com → Sign up com
   **leilakobs@gmail.com**. Confirmar o e-mail de verificação.
2. **Criar o projeto:** New project → nome `uma-pausa-para-a-alma` →
   região **São Paulo (sa-east-1)** → senha do banco (gerar uma forte e
   guardar no Secure Vault) → Create.
3. **Criar a tabela:** no Dashboard, SQL Editor → New query → colar o
   conteúdo de `leads.sql` → Run. Confirmar que a tabela `leads` aparece em
   Table Editor.
4. **Copiar as chaves:** Settings → API → copiar **Project URL** e a chave
   **anon `public`**. Guardar as duas no Secure Vault (nunca em arquivo,
   chat ou commit).
5. **Preencher na página:** em `index.html`, trocar os valores de
   `SUPABASE_URL` e `SUPABASE_ANON_KEY` (topo do `<script>`, com o comentário
   "PREENCHER ANTES DO DEPLOY") pelos valores do cofre.
6. **Testar:** abrir a página localmente (ou no deploy de teste), preencher
   o formulário com um telefone de teste e conferir o registro em Table
   Editor → `leads`.

## Passo a passo — Netlify (a fazer no navegador)

1. **Criar a conta:** https://app.netlify.com/signup → Sign up com
   **leilakobs@gmail.com**. Confirmar o e-mail de verificação.
2. **Deploy por arrastar a pasta (mais simples):** em
   https://app.netlify.com/drop, arrastar a pasta `captura-leads` inteira.
   O Netlify publica na hora e mostra a URL (ex.:
   `https://uma-pausa-advento.netlify.app` — o nome pode ser trocado em
   Site settings → Site details → Change site name).
3. **Alternativa via CLI:** `npm install -g netlify-cli` →
   `netlify login` → `netlify deploy --prod --dir captura-leads`.
4. **Conferir:** abrir a URL publicada, preencher o formulário de teste e
   confirmar o lead no Supabase + os dois downloads.
5. **Domínio próprio (depois, opcional):** o domínio
   `www.umapausaparaaalma.com.br` já está registrado (Fabio, 25/11) e o
   site ainda não está no ar. Quando a Leila quiser, dá para apontar um
   subdomínio (ex.: `advento.umapausaparaaalma.com.br`) para o Netlify em
   Site settings → Domain management.

## O que está PENDENTE (para o agente principal)

- [ ] Criar a conta Supabase (leilakobs@gmail.com) + projeto
      `uma-pausa-para-a-alma` (região São Paulo) — precisa de verificação
      de e-mail, por isso não foi feito aqui.
- [ ] Rodar `leads.sql` no SQL Editor do Supabase.
- [ ] Copiar Project URL + chave `anon` para o Secure Vault e preencher em
      `index.html` (`SUPABASE_URL` / `SUPABASE_ANON_KEY`).
- [ ] Criar a conta Netlify (leilakobs@gmail.com) e publicar a pasta
      `captura-leads` (arrastar em netlify.com/drop ou via CLI).
- [ ] Testar o fluxo completo na URL publicada (formulário → lead no
      Supabase → downloads).
- [ ] **Depois do deploy:** divulgar SOMENTE a URL da página (Netlify) nas
      descrições dos vídeos, no Linktree e nas redes — nunca a URL direta
      dos PDFs (ver a regra no topo deste documento).
- [ ] Quando a Leila mandar as referências adultas: substituir
      `ebook-a-caminho-de-belem.pdf` pela versão restilizada e republicar.

## Ver os leads

Supabase Dashboard → Table Editor → `leads` (ordenado por mais recentes).
Exportar em CSV: Table Editor → botão de exportação. Os pedidos de oração
ficam na coluna `pedido_oracao`.

## Arquivos de referência

- Identidade visual: `../ebook-advento/design-system.md`
- Ebook original: `../ebook-advento/ebook-a-caminho-de-belem.pdf`
- Imprimível original: `../ebook-advento/advento-em-familia-imprimivel.pdf`

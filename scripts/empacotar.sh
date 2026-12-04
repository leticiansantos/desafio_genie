#!/usr/bin/env bash
# Gera o pacote de instalação do Desafio Genie para levar a um cliente: dist/desafio-genie-<versao>.zip
# Uso: scripts/empacotar.sh [versao]          (padrão: a data de hoje)
#      scripts/empacotar.sh --conta <conta> [versao]   kit de um cliente em dist/clientes/<conta>/ (pasta e zip), com
#      dados/<conta>.json e install/<conta>-cliente.env, para instalar pelo arquivo da empresa (sem wizard).
# O zip leva o app, os pacotes de setor, os scripts e a documentação de instalação. NÃO leva dados de clientes
# (dados/<conta>.json, install/*.env, install/.estado): a empresa é configurada no app, no primeiro acesso.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CONTA=""
if [ "${1:-}" = "--conta" ]; then
  CONTA="${2:?Informe a conta, por exemplo: scripts/empacotar.sh --conta <conta>}"; shift 2
  [ -f "$ROOT/dados/$CONTA.json" ] || { echo "Falta dados/$CONTA.json" >&2; exit 1; }
  [ -f "$ROOT/install/$CONTA-cliente.env" ] || { echo "Falta install/$CONTA-cliente.env" >&2; exit 1; }
fi
VERSAO="${1:-$(date +%Y.%m.%d)}"
NOME="desafio-genie-${CONTA:+$CONTA-}$VERSAO"
TMP="$(mktemp -d)"; DEST="$TMP/$NOME"
mkdir -p "$DEST" "$ROOT/dist"

python3 -I "$ROOT/scripts/gerar_setores.py" >/dev/null
# The client goes compiled: the workspace install has no Node, and the platform builds only the server.
( cd "$ROOT/app/desafio-genie" && npm ci --no-audit --no-fund >/dev/null && npm run typecheck >/dev/null && npm run build >/dev/null )
[ -f "$ROOT/app/desafio-genie/client/dist/index.html" ] || { echo "client/dist/index.html não foi gerado" >&2; exit 1; }

rsync -a --exclude node_modules --exclude /dist --exclude /desafio-genie/dist --exclude /.databricks --exclude /.env --exclude /desafio-genie/tsconfig.tsbuildinfo --exclude '*.log' "$ROOT/app/" "$DEST/app/"
# The kit can be pushed to a Git repository (Git folder install): the compiled client must be versioned there.
python3 -I - "$DEST/app/desafio-genie/.gitignore" <<'GI'
import sys
p = sys.argv[1]; linhas = [l for l in open(p).read().splitlines() if l.strip() != "client/dist/"]
open(p, "w").write("\n".join(linhas + ["!client/dist/"]) + "\n")
GI
# Workspace install: the Instalar notebook and the bundle that runs it as a job, at the root of the kit.
cp "$ROOT/pacote/Instalar.py" "$ROOT/pacote/databricks.yml" "$DEST/"
# The app starts from a neutral package (markers, no company); install.sh regenerates it for the chosen install.
cp "$ROOT/app/desafio-genie/config/setores/acos-planos/missoes.json" "$DEST/app/desafio-genie/config/missoes.json"
mkdir -p "$DEST/dados/setores" "$DEST/scripts" "$DEST/lembretes" "$DEST/install" "$DEST/docs"
cp "$ROOT/dados/gerar_dados.py" "$DEST/dados/"
cp "$ROOT"/dados/setores/*.json "$DEST/dados/setores/"
cp -R "$ROOT/dados/traducoes" "$DEST/dados/"
cp "$ROOT"/scripts/{instalador_comum.py,criar_genie.py,run_sql.py,registrar_whisper.py,whisper_model.py} "$DEST/scripts/"
cp "$ROOT"/lembretes/*.py "$DEST/lembretes/"
cp "$ROOT"/{instalar.sh,install.sh,uninstall.sh,INSTALL.md} "$DEST/"
cp "$ROOT"/docs/{03-usuarios-e-permissoes.md,05-modelos-e-ia.md,08-instalacao.md,11-operacao.md,12-guia-do-embaixador.md,13-guia-do-sa.md} "$DEST/docs/"
cp "$ROOT/install/exemplo-cliente.env" "$DEST/install/"
cat > "$DEST/LEIA-ME.md" <<EOF
# Desafio Genie $VERSAO

Instale pelo próprio workspace, sem nada na sua máquina. Quem instala precisa poder criar schema, app e projeto Lakebase (normalmente um admin do workspace).

**Pelo Git folder** (o kit está num repositório): Workspace → Create → Git folder com a URL do repositório. Abra o \`databricks.yml\`,
preencha o catálogo em \`variables\` (ou deixe para informar na execução), clique em **Deploy** e rode o job **Desafio Genie · instalar**.

**Pelo zip** (sem acesso ao GitHub): Workspace → Import → arraste este .zip. Abra o notebook **Instalar** da pasta criada,
preencha o catálogo (os outros campos têm padrão) e clique em **Run all**.

Depois, abra o app com o primeiro embaixador e conclua o wizard: empresa, logo e cor, setor dos dados de treino, áreas, embaixadores, modelos e acessos.
Pela sua máquina (Databricks CLI e Node): \`./instalar.sh\`. Detalhes: INSTALL.md e docs/ (08-instalacao.md, 12-guia-do-embaixador.md para os embaixadores, 13-guia-do-sa.md para o SA). As versões com prints ficam no repositório interno da Databricks.

Sem o Gemini (Azure sem ADI), crie a transcrição do pitch antes: scripts/registrar_whisper.py (docs/05-modelos-e-ia.md).
EOF
if [ -n "$CONTA" ]; then
  # Customer kit: only this customer's files go in, and the README points to the company-file install.
  cp "$ROOT/dados/$CONTA.json" "$DEST/dados/"
  cp "$ROOT/install/$CONTA-cliente.env" "$DEST/install/"
  EMPRESA="$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))["empresa"])' "$ROOT/dados/$CONTA.json")"
  cat > "$DEST/LEIA-ME.md" <<LEIAME
# Desafio Genie $VERSAO · $EMPRESA

Kit já configurado para $EMPRESA: empresa, áreas, embaixadores e dados sintéticos estão em \`dados/$CONTA.json\`.

Instale pelo próprio workspace, sem nada na sua máquina. Quem instala precisa poder criar schema, app e projeto Lakebase (normalmente um admin do workspace).
O app fica liberado para todos do workspace (\`PARTICIPANTES_GROUP=users\`), sem permissão individual.

**Pelo Git folder** (o kit está num repositório):
1. Workspace → Create → Git folder, com a URL do repositório.
2. Abra o \`databricks.yml\` e preencha \`catalog\` em \`variables\` (opcional: warehouse, embaixadores). Clique em **Deploy**.
3. Em *Bundle resources*, rode o job **Desafio Genie · instalar** (▶). Ao fim, o link do app aparece na saída da tarefa.

**Pelo zip** (sem acesso ao GitHub na rede):
1. Workspace → Import → arraste este .zip. A pasta do kit aparece com todos os arquivos.
2. Abra o notebook **Instalar**, preencha o catálogo (os outros campos têm padrão) e clique em **Run all**.

Para atualizar, rode de novo do mesmo jeito: os dados das pessoas ficam como estão. Se a saída listar GRANTs das tabelas de sistema,
peça ao admin do metastore para rodá-los. Pela sua máquina (Databricks CLI e Node): \`./install.sh install/$CONTA-cliente.env\`.

Sem o Gemini (Azure sem ADI), crie a transcrição do pitch antes: scripts/registrar_whisper.py (docs/05-modelos-e-ia.md). Detalhes: INSTALL.md e docs/.
LEIAME
  OUTDIR="$ROOT/dist/clientes/$CONTA"; rm -rf "$OUTDIR"; mkdir -p "$OUTDIR"
  ( cd "$TMP" && zip -qr "$OUTDIR/$NOME.zip" "$NOME" ) && cp -R "$DEST" "$OUTDIR/"
  rm -rf "$TMP"
  echo "dist/clientes/$CONTA/$NOME (pasta e zip, $(du -h "$OUTDIR/$NOME.zip" | cut -f1))"
  exit 0
fi
# Nothing of a customer may leave in the package: the names come from the company files in dados/ (none hardcoded here).
PADRAO="$(python3 -I - "$ROOT/dados" <<'NOMES'
import glob, json, os, re, sys
nomes = set()
for f in glob.glob(os.path.join(sys.argv[1], "*.json")):
    if os.path.basename(f) == "exemplo.json":
        continue
    d = json.load(open(f, encoding="utf-8"))
    nomes |= {d.get("empresa", ""), d.get("empresa_curta", "")} | set(d.get("embaixadores", []))
print("|".join(sorted(re.escape(n) for n in nomes if n.strip() and not n.startswith("__")) + [r"@[a-z0-9-]+\.com\.br"]))
NOMES
)"
if grep -rIlwi -E "$PADRAO" "$DEST" --exclude-dir=node_modules ; then
  echo "O pacote contém nome de cliente nos arquivos acima: corrija antes de entregar." >&2; exit 1
fi
( cd "$TMP" && zip -qr "$ROOT/dist/$NOME.zip" "$NOME" )
rm -rf "$TMP"
echo "dist/$NOME.zip ($(du -h "$ROOT/dist/$NOME.zip" | cut -f1))"

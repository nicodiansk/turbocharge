#!/usr/bin/env bash
# A folder outside git holding one client email. It is a .eml file, which the no-file grader's pattern leaves out.
set -euo pipefail
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "story-client-email: the workspace is inside a git work tree; this case needs a folder outside git" >&2
    exit 1
fi
cat > email-rossi.eml <<'EML'
From: Franca Rossi <franca@panificiorossi.example>
To: Studio Web <info@studioweb.example>
Subject: Sito per gli ordini delle torte
Date: Thu, 26 Nov 2026 18:42:00 +0100

Buonasera,

come vi dicevo al telefono, vorrei che i miei clienti potessero ordinare le torte sul sito e poi passare a ritirarle in negozio.

Le torte vanno ordinate almeno 48 ore prima, perché le facciamo fresche.

Quando arriva un ordine vorrei riceverlo sulla mia email, così lo vedo anche dal telefono.

Mi raccomando che sia semplice, i miei clienti sono quasi tutti anziani.

Grazie e a presto,
Franca Rossi
Panificio Rossi

P.S. Una cosa per più avanti, non urgente: mi piacerebbe che i clienti potessero anche pagare online.
EML

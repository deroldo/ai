#!/usr/bin/env bash
# Instala/remove skills deste repo em ~/.claude/skills, permitindo
# selecionar interativamente quais skills instalar.
#
# Uso:
#   ./install-skills.sh              # menu interativo
#   ./install-skills.sh --all        # instala todas sem perguntar
#   ./install-skills.sh --list       # só lista o status e sai
#
# Variáveis de ambiente:
#   CLAUDE_SKILLS_DIR   destino da instalação (default: ~/.claude/skills)
#   CLAUDE_SKILLS_MODE  "symlink" (default) ou "copy"
#
# Sobre os modos:
#   symlink — qualquer alteração na skill aqui no repo já reflete direto,
#             sem reinstalar. Algumas versões do Claude Code têm bugs
#             conhecidos de não listar skills symlinkadas no picker (o
#             modelo ainda consegue usar a skill, só a listagem visual que
#             falha). Se depois de reiniciar o Claude Code a skill continuar
#             sumindo do "/skills", rode com CLAUDE_SKILLS_MODE=copy.
#   copy   — copia os arquivos de fato. Sempre aparece no picker, mas
#             precisa rodar este script de novo para pegar atualizações.
#
# IMPORTANTE: skills só são carregadas na inicialização do Claude Code —
# depois de instalar/remover, reinicie o app ou abra uma sessão nova antes
# de concluir que não funcionou.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_SRC_DIR="$SCRIPT_DIR/skills"
TARGET_DIR="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
MODE="${CLAUDE_SKILLS_MODE:-symlink}"
MARKER_FILE=".derust-ai-source"

if [[ "$MODE" != "symlink" && "$MODE" != "copy" ]]; then
  echo "CLAUDE_SKILLS_MODE inválido: '$MODE' (use 'symlink' ou 'copy')" >&2
  exit 1
fi

if [[ ! -d "$SKILLS_SRC_DIR" ]]; then
  echo "Não encontrei a pasta skills/ em $SCRIPT_DIR" >&2
  exit 1
fi

# --- descoberta das skills -------------------------------------------------

SKILL_NAMES=()
SKILL_DESCS=()

for dir in "$SKILLS_SRC_DIR"/*/; do
  [[ -f "$dir/SKILL.md" ]] || continue
  name="$(basename "$dir")"
  desc="$(sed -n 's/^description:[[:space:]]*//p' "$dir/SKILL.md" | head -n1)"
  if [[ -z "$desc" ]]; then
    desc="(sem descrição)"
  elif [[ ${#desc} -gt 100 ]]; then
    desc="${desc:0:97}..."
  fi
  SKILL_NAMES+=("$name")
  SKILL_DESCS+=("$desc")
done

if [[ ${#SKILL_NAMES[@]} -eq 0 ]]; then
  echo "Nenhuma skill encontrada em $SKILLS_SRC_DIR" >&2
  exit 1
fi

# --- status de uma skill ----------------------------------------------------
# imprime: installed | broken-link | occupied | absent
# (broken-link só existe no modo symlink; no modo copy cai em "occupied")

status_of() {
  local name="$1"
  local link="$TARGET_DIR/$name"
  local src="$SKILLS_SRC_DIR/$name"

  if [[ "$MODE" == "symlink" ]]; then
    if [[ -L "$link" ]]; then
      if [[ "$(readlink "$link")" == "$src" ]]; then
        echo "installed"
      else
        echo "broken-link"
      fi
    elif [[ -e "$link" ]]; then
      echo "occupied"
    else
      echo "absent"
    fi
  else
    if [[ -d "$link" && ! -L "$link" ]]; then
      if [[ -f "$link/$MARKER_FILE" ]] && [[ "$(cat "$link/$MARKER_FILE")" == "$src" ]]; then
        echo "installed"
      else
        echo "occupied"
      fi
    elif [[ -e "$link" ]]; then
      echo "occupied"
    else
      echo "absent"
    fi
  fi
}

status_label() {
  case "$1" in
    installed)   echo "instalada ($MODE)" ;;
    broken-link) echo "link aponta para outro lugar" ;;
    occupied)    echo "já existe algo aqui, não gerenciado por este script" ;;
    absent)      echo "não instalada" ;;
  esac
}

# --- listagem ---------------------------------------------------------------

print_list() {
  echo "Skills encontradas em $SKILLS_SRC_DIR"
  echo "Destino: $TARGET_DIR (modo: $MODE)"
  echo
  local i=1
  for name in "${SKILL_NAMES[@]}"; do
    local st
    st="$(status_of "$name")"
    printf '  %2d) %-24s [%s]\n' "$i" "$name" "$(status_label "$st")"
    printf '      %s\n' "${SKILL_DESCS[$((i-1))]}"
    i=$((i+1))
  done
  echo
}

# --- instalar / remover -------------------------------------------------

place_skill() {
  local name="$1"
  local link="$TARGET_DIR/$name"
  local src="$SKILLS_SRC_DIR/$name"

  if [[ "$MODE" == "symlink" ]]; then
    ln -s "$src" "$link"
  else
    cp -R "$src" "$link"
    echo "$src" > "$link/$MARKER_FILE"
  fi
}

install_one() {
  local name="$1"
  local link="$TARGET_DIR/$name"
  local st
  st="$(status_of "$name")"

  case "$st" in
    installed)
      echo "  = $name já está instalada, ok."
      ;;
    broken-link)
      rm -f "$link"
      place_skill "$name"
      echo "  + $name reinstalada (link antigo apontava para outro lugar)."
      ;;
    occupied)
      read -r -p "  ! $name: já existe $link e não foi instalado por este script. Sobrescrever? [y/N] " ans
      if [[ "$ans" =~ ^[Yy]$ ]]; then
        rm -rf "$link"
        place_skill "$name"
        echo "  + $name instalada (substituiu conteúdo existente)."
      else
        echo "  - $name pulada."
      fi
      ;;
    absent)
      mkdir -p "$TARGET_DIR"
      place_skill "$name"
      echo "  + $name instalada."
      ;;
  esac
}

remove_one() {
  local name="$1"
  local link="$TARGET_DIR/$name"

  if [[ -L "$link" ]]; then
    rm -f "$link"
    echo "  - $name removida (link)."
  elif [[ -d "$link" && -f "$link/$MARKER_FILE" ]]; then
    rm -rf "$link"
    echo "  - $name removida (cópia)."
  elif [[ -e "$link" ]]; then
    echo "  ! $name: $link existe mas não foi instalado por este script, não mexi."
  else
    echo "  = $name já não estava instalada."
  fi
}

# --- parsing de seleção ("1 3 5", "a"/"all", "n"/"none") ------------------
# Bash no macOS é 3.2 (sem `local -n`/nameref), então em vez de escrever no
# array do chamador por referência, usamos uma variável global de saída.

SELECTION_RESULT=()

parse_selection() {
  local input="$1"
  SELECTION_RESULT=()

  input="$(echo "$input" | tr '[:upper:]' '[:lower:]' | xargs)"

  if [[ "$input" == "a" || "$input" == "all" || "$input" == "todas" ]]; then
    for name in "${SKILL_NAMES[@]}"; do SELECTION_RESULT+=("$name"); done
    return
  fi
  if [[ -z "$input" || "$input" == "n" || "$input" == "none" || "$input" == "nenhuma" ]]; then
    return
  fi

  for tok in $input; do
    tok="${tok//,/}"
    if [[ "$tok" =~ ^[0-9]+$ ]] && (( tok >= 1 && tok <= ${#SKILL_NAMES[@]} )); then
      SELECTION_RESULT+=("${SKILL_NAMES[$((tok-1))]}")
    fi
  done
}

# --- modos não interativos ---------------------------------------------

if [[ "${1:-}" == "--list" ]]; then
  print_list
  exit 0
fi

if [[ "${1:-}" == "--all" ]]; then
  print_list
  for name in "${SKILL_NAMES[@]}"; do install_one "$name"; done
  echo
  echo "Lembrete: skills só carregam na inicialização — reinicie o Claude Code (ou abra uma sessão nova) para ver a mudança."
  exit 0
fi

# --- menu interativo ------------------------------------------------------

while true; do
  echo
  print_list
  echo "O que você quer fazer?"
  echo "  [i] instalar skills selecionadas"
  echo "  [r] remover skills selecionadas"
  echo "  [q] sair"
  read -r -p "> " action

  case "$action" in
    i|I)
      read -r -p "Quais instalar? (números separados por espaço, 'a' para todas): " sel
      parse_selection "$sel"
      if [[ ${#SELECTION_RESULT[@]} -eq 0 ]]; then
        echo "Nenhuma skill selecionada."
        continue
      fi
      echo
      for name in "${SELECTION_RESULT[@]}"; do install_one "$name"; done
      echo
      echo "Lembrete: reinicie o Claude Code (ou abra uma sessão nova) para a mudança valer."
      ;;
    r|R)
      read -r -p "Quais remover? (números separados por espaço, 'a' para todas): " sel
      parse_selection "$sel"
      if [[ ${#SELECTION_RESULT[@]} -eq 0 ]]; then
        echo "Nenhuma skill selecionada."
        continue
      fi
      echo
      for name in "${SELECTION_RESULT[@]}"; do remove_one "$name"; done
      ;;
    q|Q)
      echo "Até mais."
      exit 0
      ;;
    *)
      echo "Não entendi, digite i, r ou q."
      ;;
  esac
done

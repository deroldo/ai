#!/usr/bin/env bash
# Instala/remove skills deste repo em ~/.claude/skills via symlink,
# permitindo selecionar interativamente quais skills instalar.
#
# Uso:
#   ./install-skills.sh              # menu interativo
#   ./install-skills.sh --all        # instala todas sem perguntar
#   ./install-skills.sh --list       # só lista o status e sai
#
# Variável de ambiente CLAUDE_SKILLS_DIR sobrescreve o destino
# (default: ~/.claude/skills).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_SRC_DIR="$SCRIPT_DIR/skills"
TARGET_DIR="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"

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

status_of() {
  local name="$1"
  local link="$TARGET_DIR/$name"
  local src="$SKILLS_SRC_DIR/$name"

  if [[ -L "$link" ]]; then
    if [[ "$(cd "$(dirname "$link")" && readlink "$link")" == "$src" || "$(readlink -f "$link" 2>/dev/null)" == "$(cd "$src" && pwd)" ]]; then
      echo "installed"
    else
      echo "broken-link"
    fi
  elif [[ -e "$link" ]]; then
    echo "occupied"
  else
    echo "absent"
  fi
}

status_label() {
  case "$1" in
    installed)   echo "instalada" ;;
    broken-link) echo "link aponta para outro lugar" ;;
    occupied)    echo "já existe algo aqui (não é link)" ;;
    absent)      echo "não instalada" ;;
  esac
}

# --- listagem ---------------------------------------------------------------

print_list() {
  echo "Skills encontradas em $SKILLS_SRC_DIR"
  echo "Destino: $TARGET_DIR"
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

install_one() {
  local name="$1"
  local link="$TARGET_DIR/$name"
  local src="$SKILLS_SRC_DIR/$name"
  local st
  st="$(status_of "$name")"

  case "$st" in
    installed)
      echo "  = $name já está instalada, ok."
      ;;
    occupied)
      read -r -p "  ! $name: já existe $link e não é um link para este repo. Sobrescrever? [y/N] " ans
      if [[ "$ans" =~ ^[Yy]$ ]]; then
        rm -rf "$link"
        ln -s "$src" "$link"
        echo "  + $name instalada (substituiu conteúdo existente)."
      else
        echo "  - $name pulada."
      fi
      ;;
    broken-link)
      rm -f "$link"
      ln -s "$src" "$link"
      echo "  + $name reinstalada (link antigo apontava para outro lugar)."
      ;;
    absent)
      mkdir -p "$TARGET_DIR"
      ln -s "$src" "$link"
      echo "  + $name instalada."
      ;;
  esac
}

remove_one() {
  local name="$1"
  local link="$TARGET_DIR/$name"
  if [[ -L "$link" ]]; then
    rm -f "$link"
    echo "  - $name removida."
  elif [[ -e "$link" ]]; then
    echo "  ! $name: $link existe mas não é um link criado por este script, não mexi."
  else
    echo "  = $name já não estava instalada."
  fi
}

# --- parsing de seleção (\"1 3 5\", \"a\"/\"all\", \"n\"/\"none\") ------------------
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

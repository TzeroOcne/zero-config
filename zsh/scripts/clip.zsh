# trim trailing newline before clipboard
clip() {
  if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" || "$OSTYPE" == "win32" ]]; then
    # Windows: clip.exe
    sed -z 's/\n$//' | clip.exe
  elif [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS: pbcopy
    sed -z 's/\n$//' | pbcopy
  else
    # Linux: xclip or xsel
    if command -v xclip >/dev/null 2>&1; then
      sed -z 's/\n$//' | xclip -selection clipboard
    elif command -v xsel >/dev/null 2>&1; then
      sed -z 's/\n$//' | xsel --clipboard --input
    else
      echo "No clipboard tool found (need xclip or xsel)" >&2
      return 1
    fi
  fi
}
# opencode
export PATH=$HOME/.opencode/bin:$PATH
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
export PATH="$JAVA_HOME/bin:$PATH"

export ANDROID_HOME="$HOME/Android/Sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"

# >>> Codex installer >>>
export PATH="$HOME/.local/bin:$PATH"
# <<< Codex installer <<<

if command -v starship >/dev/null 2>&1; then
    eval "$(starship init zsh)"
fi
if command -v fastfetch >/dev/null 2>&1; then
    fastfetch
fi


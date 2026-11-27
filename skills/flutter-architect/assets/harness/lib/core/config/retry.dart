/// O Riverpod 3 repete sozinho um provider que falha, o que segura a tela em
/// loading e repete chamadas. Aqui o erro aparece na hora e quem repete é a
/// pessoa, pelo botão.
Duration? noRetry(int retryCount, Object error) => null;

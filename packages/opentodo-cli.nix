{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  stdenv,
}:

buildGoModule (finalAttrs: {
  pname = "opentodo-cli";
  version = "1.21.1";

  src = fetchFromGitHub {
    owner = "OpenTodoApp";
    repo = "OpenTodo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZUirJSGdpJQjKWpyQyBVAY4jaf/EXm1fAk0Sa5Ko7cw=";
  };
  vendorHash = "sha256-8ncERvllkrc4jWaT5mmXUkhlbf/pla/JDsyn4uwaSDo=";

  subPackages = [ "cmd/ot" ];
  env.CGO_ENABLED = 0;
  ldflags = [
    "-s"
    "-w"
    "-X main.version=v${finalAttrs.version}"
  ];

  nativeBuildInputs = [ installShellFiles ];
  postInstall = ''
    installShellCompletion --cmd ot \
      --bash internal/cli/completion/ot.bash \
      --zsh internal/cli/completion/ot.zsh \
      --fish internal/cli/completion/ot.fish
  '';

  doInstallCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  installCheckPhase = ''
    runHook preInstallCheck
    test "$("$out/bin/ot" version)" = 'ot v${finalAttrs.version}'
    runHook postInstallCheck
  '';

  meta = {
    description = "Command-line client for OpenTodo";
    homepage = "https://open-todo.app/";
    license = lib.licenses.agpl3Only;
    mainProgram = "ot";
  };
})

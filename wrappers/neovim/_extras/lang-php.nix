# LazyVim extra: lang.php — see lua/plugins/lang/php.lua
{ pkgs, ... }:
let
  # Mason's `php-debug-adapter`: node + the vscode-php-debug extension.
  php-debug-adapter = pkgs.writeShellScriptBin "php-debug-adapter" ''
    exec ${pkgs.lib.getExe pkgs.nodejs} \
      ${pkgs.vscode-extensions.xdebug.php-debug}/share/vscode/extensions/xdebug.php-debug/out/phpDebug.js "$@"
  '';
in
{
  config.specs.lang-php = {
    lazy = true;
    data = with pkgs.vimPlugins; [
      neotest-pest
      neotest-phpunit
    ];
    runtimePkgs = [
      pkgs.phpactor # phpactor (intelephense is unfree)
      pkgs.phpPackages.php-codesniffer # phpcs, phpcbf
      pkgs.phpPackages.php-cs-fixer # php-cs-fixer
      php-debug-adapter
    ];
  };
}

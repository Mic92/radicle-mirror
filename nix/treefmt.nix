{ pkgs, ... }:
{
  runtimeInputs = [
    pkgs.go
    pkgs.nixfmt
  ];
  settings = {
    formatter = {
      gofmt = {
        command = "gofmt";
        options = [ "-w" ];
        includes = [ "*.go" ];
      };
      nixfmt = {
        command = "nixfmt";
        includes = [ "*.nix" ];
      };
    };
  };
}

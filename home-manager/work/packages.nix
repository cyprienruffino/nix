# Work-only packages, mirroring home-manager/packages.nix: a flat list of
# plain package names. Anything needing more than a name gets its own module
# under packages/. Gated on custom.work.enable like every work module.
{ config, lib, pkgs, pkgsUnstable, ... }:

{
  config = lib.mkIf config.custom.work.enable {
    home.packages = with pkgs; [
      awscli2
      (google-cloud-sdk.withExtraComponents [
        google-cloud-sdk.components.gke-gcloud-auth-plugin
      ])
      terraform
      opentofu
      nodejs
      packer
      kubectl
      kubernetes-helm
      helmfile
      circleci-cli
      kubelogin-oidc
      kubie
      kustomize
      argocd
      k9s
      stu
      # IDE launcher. Stable pins a toolbox tarball JetBrains has since pulled
      # from the CDN (404), so take it from unstable.
      pkgsUnstable.jetbrains-toolbox
    ];
  };
}

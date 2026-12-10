{
  lib,
  fetchFromGitHub,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "prolog-fmt";
  version = "0.1.0";

  src = fetchFromGitHub {
    owner = "exlee";
    repo = "prolog-fmt";
    # tag = finalAttrs.version;
    rev = "master";
    hash = "sha256-vcUW6SSXOrt9ZvB+t6iKdWP6VWvriGEliXIb11JlitY=";
  };

  cargoHash = "sha256-/81h4rc3zDRZhVgvOvigc0he34NlZMycJhZvHbnjrjw=";

  meta = {
    description = "Discovery-driven formatter for Prolog source files";
    homepage = "https://github.com/exlee/prolog-fmt";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})

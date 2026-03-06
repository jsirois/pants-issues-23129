#!/usr/bin/env bash

set -euo pipefail

# Split apart the production scie-pants binary so we can edit it.
SCIE=split pants /tmp/scie-pants-split

# Edit the tool.pex with the install bug(s).
cd /tmp/scie-pants-split/
unzip -qd tools.pex-edit tools.pex
patch tools.pex-edit/scie_pants/install_pants.py /tmp/tools.pex-patch
cp tools.pex-edit/PEX-INFO .
jq '.strip_pex_env = false' PEX-INFO > tools.pex-edit/PEX-INFO
rm tools.pex
cd tools.pex-edit/
echo '#!/usr/bin/env python' | cat - <(zip -qr - .) > ../tools.pex
chmod +x ../tools.pex
cd ..

# Now fix up the lift manifest to account for the above.
cp lift.json lift.json.orig
jq "
.scie.jump.version = \"0.14.0\"
| (
    .scie.lift.files[] | select(.name == \"tools.pex\")
).hash = \"$(sha256sum tools.pex | cut -d' ' -f1)\"
| (
    .scie.lift.files[] | select(.name == \"tools.pex\")
).size = $(wc -c tools.pex | cut -d' ' -f1)
" lift.json.orig > lift.json

# Build the scie-pants scie and replace the production scie-pants binary with it.
./scie-jump
mv /tmp/bin/pants /tmp/bin/pants.orig
ln -s $PWD/scie-pants /tmp/bin/pants

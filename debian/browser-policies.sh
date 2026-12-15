#!/bin/sh
# Generates policy files from certs/*.crt for Firefox and Chromium.
set -eu
export LC_ALL=C

cadir=$1
ff= cr= sep=
for crt in certs/*.crt; do
	[ -f "$crt" ] || continue
	openssl x509 -in "$crt" -noout -checkend 0 >/dev/null
	openssl x509 -in "$crt" -noout -text | grep -q 'CA:TRUE' || { echo "Not a CA certificate: $crt" >&2; exit 1; }
	cr="$cr$sep\"$(openssl x509 -in "$crt" -outform DER | base64 -w0)\""
	ff="$ff$sep\"$cadir/${crt##*/}\""
	sep=,
done

mkdir -p debian/policies
printf '{"CACertificates": [%s]}\n' "$cr" > debian/policies/froonix-ca.json
printf '{"policies": {"Certificates": {"Install": [%s]}}}\n' "$ff" > debian/policies/policies.json

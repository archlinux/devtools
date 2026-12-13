bats_require_minimum_version 1.5.0

export _DEVTOOLS_LIBRARY_DIR="${PWD}/src"

_get_upstream_version() {
	source "${_DEVTOOLS_LIBRARY_DIR}/lib/version/check.sh"
	get_upstream_version "$@"
}

setup() {
	cd "${BATS_TEST_TMPDIR}"

	# fake nvchecker reporting ${FAKE_VERSION} as the upstream version of foo
	mkdir bin
	cat > bin/nvchecker <<'EOF'
#!/bin/bash
jq --null-input --compact-output --arg version "${FAKE_VERSION}" \
	'{name: "foo", version: $version, event: "updated", level: "info"}'
EOF
	chmod +x bin/nvchecker
	export PATH="${BATS_TEST_TMPDIR}/bin:${PATH}"

	# don't pick up a real nvchecker keyfile
	export XDG_CONFIG_HOME="${BATS_TEST_TMPDIR}"

	printf '[foo]\nsource = "github"\ngithub = "foo/foo"\n' > .nvchecker.toml
	pkgbase=foo
}

@test "get_upstream_version returns a valid version" {
	export FAKE_VERSION=1.2.3
	run _get_upstream_version
	[[ ${status} -eq 0 ]]
	[[ ${output} == 1.2.3 ]]
}

@test "get_upstream_version rejects an invalid version" {
	local ver
	for ver in '9;touch${IFS}FOO|e;#' '9$(touch${IFS}FOO)' '1.2-rc1' '1:1.0' '~root' $'1.0\n2' $'1.0\e[31m'; do
		export FAKE_VERSION="${ver}"
		run ! _get_upstream_version
		[[ ${output} == "invalid upstream version: "* ]]
	done
	[[ ! -e FOO ]]
}

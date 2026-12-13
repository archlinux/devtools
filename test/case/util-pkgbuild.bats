bats_require_minimum_version 1.5.0

export _DEVTOOLS_LIBRARY_DIR="${PWD}/src"

_set_pkgver() {
	source "${_DEVTOOLS_LIBRARY_DIR}/lib/util/pkgbuild.sh"
	pkgbuild_set_pkgver "$@"
}

_original_pkgbuild() {
	printf 'pkgname=foo\npkgver=1.0\npkgrel=3\n'
}

setup() {
	cd "${BATS_TEST_TMPDIR}"
	_original_pkgbuild > PKGBUILD
	pkgver=1.0
}

@test "pkgbuild_set_pkgver rejects sed/shell metacharacters" {
	run ! _set_pkgver '9;touch${IFS}FOO|e;#'
	[[ ! -e FOO ]]
	diff <(_original_pkgbuild) PKGBUILD

	run ! _set_pkgver '9$(touch${IFS}FOO)'
	diff <(_original_pkgbuild) PKGBUILD
}

@test "pkgbuild_set_pkgver rejects a leading tilde" {
	run ! _set_pkgver '~root'
	diff <(_original_pkgbuild) PKGBUILD
}

@test "pkgbuild_set_pkgver rejects characters makepkg forbids" {
	local ver
	for ver in '1.0-1' '1:1.0' '1.0/2' '1.0 2' $'1.0\t2' $'1.0\n2' ''; do
		run ! _set_pkgver "${ver}"
		diff <(_original_pkgbuild) PKGBUILD
	done
}

@test "pkgbuild_set_pkgver accepts a normal version" {
	_set_pkgver 1.2.0
	grep -qx 'pkgver=1.2.0' PKGBUILD
}

@test "pkgbuild_set_pkgver accepts a tilde within the version" {
	_set_pkgver '2.0~beta1'
	grep -qx 'pkgver=2.0~beta1' PKGBUILD
}

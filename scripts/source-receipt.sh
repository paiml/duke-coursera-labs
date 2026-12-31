#!/bin/sh
# Emit verifiable per-demo provenance receipts (JSON) for the current clean commit.
# Refuses dirty/untracked state, non-100% coverage, failed comply/contracts, symlinks, untracked commands.out, or 0 demos.
set -eu
LC_ALL=C
export LC_ALL

REPO_NAME='duke-coursera-labs'

err() {
  printf 'RED receipt: %s\n' "$1" >&2
  return 1
}

is_hex() {
  val="$1"
  len="$2"
  [ "${#val}" -eq "${len}" ] || return 1
  case "${val}" in *[!0-9a-f]*) return 1 ;; *) return 0 ;; esac
}

is_full_coverage() {
  case "$1" in 100 | 100.0 | 100.00 | 100.000) return 0 ;; *) return 1 ;; esac
}

safe_name() {
  case "$1" in '' | . | .. | *[!A-Za-z0-9._-]*) return 1 ;; *) return 0 ;; esac
}

safe_ref() {
  case "$1" in *[!A-Za-z0-9._/@:+-]*) return 1 ;; *) return 0 ;; esac
}

sha256_stdin() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum | awk '{print $1}'
  else
    shasum -a 256 | awk '{print $1}'
  fi
}

# Drop doubled slashes, `.` parts and the last slash. `..` stays: behind a link it means another folder.
tidy_dir() {
  printf '%s\n' "$1" | sed -e 's#//*#/#g' -e ':dot' -e 's#/\./#/#g' -e 't dot' -e 's#/\.$#/#' -e 's#\(.\)/$#\1#'
}

drop_h_tmp() {
  if [ -n "${h_tmp}" ]; then
    rm -f "${h_tmp}"
  fi
}

hash_commands_out() {
  h_root="$1"
  h_demo="$2"
  h_git="$3"
  h_dir="${h_root}/demos/${h_demo}"
  h_file="${h_dir}/commands.out"

  [ ! -L "${h_dir}" ] || err "symlinked demo dir: ${h_demo}" || return 1
  [ -d "${h_dir}" ] || err "missing demo dir: ${h_demo}" || return 1
  [ ! -L "${h_file}" ] || err "symlinked commands.out for ${h_demo}" || return 1
  [ -f "${h_file}" ] || err "missing commands.out for ${h_demo}" || return 1
  [ -s "${h_file}" ] || err "empty commands.out for ${h_demo}" || return 1

  if [ "${h_git}" = 'yes' ]; then
    h_rel="demos/${h_demo}/commands.out"
    h_spec="HEAD:${h_rel}"
    h_tree="$(git -C "${h_root}" ls-tree HEAD -- "${h_rel}" 2>/dev/null || true)"
    case "${h_tree}" in
      '100644 blob '* | '100755 blob '*) ;;
      *) err "commands.out not a regular blob in HEAD for ${h_demo}"; return 1 ;;
    esac
    h_size="$(git -C "${h_root}" cat-file -s "${h_spec}" 2>/dev/null || printf '0')"
    [ "${h_size}" -gt 0 ] || err "empty HEAD blob commands.out for ${h_demo}" || return 1
    # A subshell of its own: the trap ends with it and clears the file on every way out.
    (
      h_tmp=''
      trap drop_h_tmp EXIT
      trap 'exit 1' HUP INT TERM
      h_tmp="$(mktemp)" || exit 1
      git -C "${h_root}" cat-file blob "${h_spec}" >"${h_tmp}" 2>/dev/null || err "unreadable HEAD blob commands.out for ${h_demo}" || exit 1
      h_got="$(wc -c <"${h_tmp}")" || exit 1
      [ "$((h_got))" -eq "${h_size}" ] || err "short HEAD blob commands.out for ${h_demo}" || exit 1
      sha256_stdin <"${h_tmp}"
    )
  else
    sha256_stdin <"${h_file}"
  fi
}

emit_one_receipt() {
  root="$1"
  out_dir="$2"
  demo="$3"
  commit="$4"
  tree_sha="$5"
  workflow_ref="$6"
  pmat_state="$7"
  cov_pct="$8"
  pv_state="$9"
  git_mode="${10:-no}"

  safe_name "${demo}" || err "unsafe demo name: ${demo}" || return 1
  [ "${pmat_state}" = pass ] || err 'pmat comply did not pass' || return 1
  [ "${pv_state}" = pass ] || err 'pv contracts did not pass' || return 1
  is_full_coverage "${cov_pct}" || err "coverage_pct must be 100.0 (got ${cov_pct})" || return 1
  is_hex "${commit}" 40 || err 'invalid commit sha' || return 1
  is_hex "${tree_sha}" 40 || err 'invalid tree sha' || return 1
  [ -n "${workflow_ref}" ] || err 'empty workflow_ref' || return 1
  safe_ref "${workflow_ref}" || err 'invalid character in workflow_ref' || return 1

  cmd_sha="$(hash_commands_out "${root}" "${demo}" "${git_mode}")" || return 1
  is_hex "${cmd_sha}" 64 || err "bad commands.out sha256 for ${demo}" || return 1

  out_file="${out_dir}/${demo}.source-receipt.json"
  [ ! -L "${out_file}" ] || err "refusing symlink target: ${out_file}" || return 1

  q='"'
  {
    printf '{\n  %sschema_version%s: 1,\n' "${q}" "${q}"
    printf '  %srepo%s: %s%s%s,\n' "${q}" "${q}" "${q}" "${REPO_NAME}" "${q}"
    printf '  %sdemo%s: %s%s%s,\n' "${q}" "${q}" "${q}" "${demo}" "${q}"
    printf '  %scommit%s: %s%s%s,\n' "${q}" "${q}" "${q}" "${commit}" "${q}"
    printf '  %stree_sha%s: %s%s%s,\n' "${q}" "${q}" "${q}" "${tree_sha}" "${q}"
    printf '  %sworkflow_ref%s: %s%s%s,\n' "${q}" "${q}" "${q}" "${workflow_ref}" "${q}"
    printf '  %spmat_comply%s: %spass%s,\n' "${q}" "${q}" "${q}" "${q}"
    printf '  %scoverage_pct%s: 100.0,\n' "${q}" "${q}"
    printf '  %spv_contracts%s: %spass%s,\n' "${q}" "${q}" "${q}" "${q}"
    printf '  %scommands_out_sha256%s: %s%s%s\n}\n' "${q}" "${q}" "${q}" "${cmd_sha}" "${q}"
  } >"${out_file}"
}

emit_tree_receipts() {
  root="$1"
  out_dir="$2"
  only_demo="$3"
  commit="$4"
  tree_sha="$5"
  workflow_ref="$6"
  pmat_state="$7"
  cov_pct="$8"
  pv_state="$9"
  git_mode="${10:-no}"

  # The folder must be its own physical path: a link or `..` anywhere in it is refused.
  out_dir="$(tidy_dir "${out_dir}")"
  [ -d "${out_dir}" ] || err "output dir missing: ${out_dir}" || return 1
  physical="$(realpath "${out_dir}")" || err "output dir unreadable: ${out_dir}" || return 1
  case "${physical}" in
    "${out_dir}") ;;
    *) err "output dir is not a plain path (link or ..): ${out_dir}"; return 1 ;;
  esac
  count=0
  if [ -n "${only_demo}" ]; then
    emit_one_receipt "${root}" "${out_dir}" "${only_demo}" "${commit}" "${tree_sha}" "${workflow_ref}" "${pmat_state}" "${cov_pct}" "${pv_state}" "${git_mode}" || return 1
    count=1
  else
    for dir in "${root}"/demos/*/; do
      [ -d "${dir}" ] || continue
      name="${dir%/}"
      name="${name##*/}"
      emit_one_receipt "${root}" "${out_dir}" "${name}" "${commit}" "${tree_sha}" "${workflow_ref}" "${pmat_state}" "${cov_pct}" "${pv_state}" "${git_mode}" || return 1
      count=$((count + 1))
    done
  fi
  [ "${count}" -gt 0 ] || err 'anti-vacuity: emitted zero receipts' || return 1
  printf 'ok receipt: emitted %s receipt(s)\n' "${count}"
}

FAULTS=0

expect_fail() {
  label="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    err "self-test failed: planted bad case passed (${label})"
    exit 1
  fi
  FAULTS=$((FAULTS + 1))
}

with_path() {
  (
    PATH="$1:${PATH}"
    export PATH
    shift
    "$@"
  )
}

run_self_test() {
  work="$(mktemp -d)"
  trap 'rm -rf "${work:?}"' EXIT
  work="$(cd -P "${work}" && pwd -P)"
  TMPDIR="${work}/tmp"
  export TMPDIR
  good_sha='0123456789abcdef0123456789abcdef01234567'
  bad_hex='0123456789abcdef0123456789abcdef0123456g'
  good_ref='paiml/duke-coursera-labs/.github/workflows/ci.yml@refs/heads/main'
  tab_ref="$(printf 'a/b@c\011d')"
  cr_ref="$(printf 'a/b@c\015d')"

  mkdir -p "${work}/tmp" "${work}/repo/demos/sample" "${work}/out/sub" "${work}/repo/demos/empty" "${work}/repo/demos/nocmd" "${work}/repo/demos/sym" "${work}/empty-repo/demos"
  printf '$ echo ok\nok\n' >"${work}/repo/demos/sample/commands.out"
  : >"${work}/repo/demos/empty/commands.out"
  ln -sfn "${work}/repo/demos/sample/commands.out" "${work}/repo/demos/sym/commands.out"
  ln -sfn "${work}/out" "${work}/out-link"

  emit_tree_receipts "${work}/repo" "${work}/out" 'sample' "${good_sha}" "${good_sha}" "${good_ref}" 'pass' '100.0' 'pass' 'no' >/dev/null
  if command -v python3 >/dev/null 2>&1; then
    python3 -m json.tool "${work}/out/sample.source-receipt.json" >/dev/null || err 'self-test: invalid json' || exit 1
  fi
  grep -Fq '100.0' "${work}/out/sample.source-receipt.json" || err 'self-test: missing coverage_pct' || exit 1
  grep -Fq 'pmat_comply' "${work}/out/sample.source-receipt.json" || err 'self-test: missing pmat_comply' || exit 1
  grep -Fq 'pv_contracts' "${work}/out/sample.source-receipt.json" || err 'self-test: missing pv_contracts' || exit 1

  for spelling in "${work}/out/" "${work}//out" "${work}/./out" "${work}/././out/." "/${work}/out/.//"; do
    rm -f "${work}/out/sample.source-receipt.json"
    emit_tree_receipts "${work}/repo" "${spelling}" 'sample' "${good_sha}" "${good_sha}" "${good_ref}" 'pass' '100.0' 'pass' 'no' >/dev/null
    [ -s "${work}/out/sample.source-receipt.json" ] || err "self-test: no receipt for ${spelling}" || exit 1
  done
  [ "$(tidy_dir //.)" = / ] || err 'self-test: the root folder is not kept' || exit 1

  expect_fail 'coverage 99.0' emit_tree_receipts "${work}/repo" "${work}/out" 'sample' "${good_sha}" "${good_sha}" "${good_ref}" 'pass' '99.0' 'pass' 'no'
  expect_fail 'pmat fail' emit_tree_receipts "${work}/repo" "${work}/out" 'sample' "${good_sha}" "${good_sha}" "${good_ref}" 'fail' '100.0' 'pass' 'no'
  expect_fail 'pv fail' emit_tree_receipts "${work}/repo" "${work}/out" 'sample' "${good_sha}" "${good_sha}" "${good_ref}" 'pass' '100.0' 'fail' 'no'
  expect_fail 'short commit' emit_tree_receipts "${work}/repo" "${work}/out" 'sample' 'deadbeef' "${good_sha}" "${good_ref}" 'pass' '100.0' 'pass' 'no'
  expect_fail 'non-hex commit' emit_tree_receipts "${work}/repo" "${work}/out" 'sample' "${bad_hex}" "${good_sha}" "${good_ref}" 'pass' '100.0' 'pass' 'no'
  expect_fail 'bad tree_sha' emit_tree_receipts "${work}/repo" "${work}/out" 'sample' "${good_sha}" "${bad_hex}" "${good_ref}" 'pass' '100.0' 'pass' 'no'
  expect_fail 'empty ref' emit_tree_receipts "${work}/repo" "${work}/out" 'sample' "${good_sha}" "${good_sha}" '' 'pass' '100.0' 'pass' 'no'
  expect_fail 'tab in ref' emit_tree_receipts "${work}/repo" "${work}/out" 'sample' "${good_sha}" "${good_sha}" "${tab_ref}" 'pass' '100.0' 'pass' 'no'
  expect_fail 'cr in ref' emit_tree_receipts "${work}/repo" "${work}/out" 'sample' "${good_sha}" "${good_sha}" "${cr_ref}" 'pass' '100.0' 'pass' 'no'
  expect_fail 'quote in ref' emit_tree_receipts "${work}/repo" "${work}/out" 'sample' "${good_sha}" "${good_sha}" 'a/b"c' 'pass' '100.0' 'pass' 'no'
  expect_fail 'traversal demo' emit_tree_receipts "${work}/repo" "${work}/out" '../evil' "${good_sha}" "${good_sha}" "${good_ref}" 'pass' '100.0' 'pass' 'no'
  expect_fail 'empty commands.out' emit_tree_receipts "${work}/repo" "${work}/out" 'empty' "${good_sha}" "${good_sha}" "${good_ref}" 'pass' '100.0' 'pass' 'no'
  expect_fail 'missing commands.out' emit_tree_receipts "${work}/repo" "${work}/out" 'nocmd' "${good_sha}" "${good_sha}" "${good_ref}" 'pass' '100.0' 'pass' 'no'
  expect_fail 'symlink commands.out' emit_tree_receipts "${work}/repo" "${work}/out" 'sym' "${good_sha}" "${good_sha}" "${good_ref}" 'pass' '100.0' 'pass' 'no'
  expect_fail 'missing out dir' emit_tree_receipts "${work}/repo" "${work}/no-such-out" 'sample' "${good_sha}" "${good_sha}" "${good_ref}" 'pass' '100.0' 'pass' 'no'
  expect_fail 'symlink out dir' emit_tree_receipts "${work}/repo" "${work}/out-link" 'sample' "${good_sha}" "${good_sha}" "${good_ref}" 'pass' '100.0' 'pass' 'no'
  expect_fail 'symlink out dir with slash' emit_tree_receipts "${work}/repo" "${work}/out-link/" 'sample' "${good_sha}" "${good_sha}" "${good_ref}" 'pass' '100.0' 'pass' 'no'
  expect_fail 'symlink out dir with slashes' emit_tree_receipts "${work}/repo" "${work}/out-link//" 'sample' "${good_sha}" "${good_sha}" "${good_ref}" 'pass' '100.0' 'pass' 'no'
  expect_fail 'symlink out dir with dot' emit_tree_receipts "${work}/repo" "${work}/out-link/." 'sample' "${good_sha}" "${good_sha}" "${good_ref}" 'pass' '100.0' 'pass' 'no'
  expect_fail 'symlink out dir with dot and slash' emit_tree_receipts "${work}/repo" "${work}/out-link/./" 'sample' "${good_sha}" "${good_sha}" "${good_ref}" 'pass' '100.0' 'pass' 'no'
  expect_fail 'symlink above out dir' emit_tree_receipts "${work}/repo" "${work}/out-link/sub" 'sample' "${good_sha}" "${good_sha}" "${good_ref}" 'pass' '100.0' 'pass' 'no'
  expect_fail 'back through a symlink' emit_tree_receipts "${work}/repo" "${work}/out-link/sub/.." 'sample' "${good_sha}" "${good_sha}" "${good_ref}" 'pass' '100.0' 'pass' 'no'
  expect_fail 'dot-dot in out dir' emit_tree_receipts "${work}/repo" "${work}/out/sub/.." 'sample' "${good_sha}" "${good_sha}" "${good_ref}" 'pass' '100.0' 'pass' 'no'
  expect_fail 'zero demos' emit_tree_receipts "${work}/empty-repo" "${work}/out" '' "${good_sha}" "${good_sha}" "${good_ref}" 'pass' '100.0' 'pass' 'no'

  if command -v git >/dev/null 2>&1; then
    mkdir -p "${work}/gitrepo/demos/tracked" "${work}/gitrepo/demos/untracked"
    awk 'BEGIN { for (i = 1; i <= 2000; i++) print i * 7919 }' >"${work}/gitrepo/demos/tracked/commands.out"
    printf 'untracked\n' >"${work}/gitrepo/demos/untracked/commands.out"
    (
      cd "${work}/gitrepo" || exit 1
      git init -q
      git config user.name 'test'
      git config user.email 'test@example.com'
      git add demos/tracked/commands.out
      git commit -q -m 'init'
    )
    gcommit="$(git -C "${work}/gitrepo" rev-parse HEAD)"
    gtree="$(git -C "${work}/gitrepo" rev-parse 'HEAD^{tree}')"
    emit_tree_receipts "${work}/gitrepo" "${work}/out" 'tracked' "${gcommit}" "${gtree}" "${good_ref}" 'pass' '100.0' 'pass' 'yes' >/dev/null
    expect_fail 'untracked git blob' emit_tree_receipts "${work}/gitrepo" "${work}/out" 'untracked' "${gcommit}" "${gtree}" "${good_ref}" 'pass' '100.0' 'pass' 'yes'

    # A git that ends well after half of the blob.
    real_git="$(command -v git)"
    mkdir -p "${work}/bin"
    # shellcheck disable=SC2016 # the stub expands these itself
    printf '#!/bin/sh\ncase "$*" in *"cat-file blob"*) echo half; exit 0 ;; esac\nexec "%s" "$@"\n' "${real_git}" >"${work}/bin/git"
    chmod +x "${work}/bin/git"
    expect_fail 'half a blob, status 0' with_path "${work}/bin" emit_tree_receipts "${work}/gitrepo" "${work}/out" 'tracked' "${gcommit}" "${gtree}" "${good_ref}" 'pass' '100.0' 'pass' 'yes'

    # A blob whose header is readable and whose body is cut off.
    blob="$(git -C "${work}/gitrepo" rev-parse 'HEAD:demos/tracked/commands.out')"
    blob_file="${work}/gitrepo/.git/objects/$(printf '%s' "${blob}" | cut -c1-2)/$(printf '%s' "${blob}" | cut -c3-)"
    chmod u+w "${blob_file}"
    dd if=/dev/null of="${blob_file}" bs=512 seek=1 count=0 2>/dev/null
    [ "$(git -C "${work}/gitrepo" cat-file -s "${blob}")" -gt 512 ] || err 'self-test: cut blob has no readable header' || exit 1
    expect_fail 'cut git blob' emit_tree_receipts "${work}/gitrepo" "${work}/out" 'tracked' "${gcommit}" "${gtree}" "${good_ref}" 'pass' '100.0' 'pass' 'yes'
  fi

  [ -z "$(ls -A "${work}/tmp")" ] || err 'self-test: temporary files left behind' || exit 1
  printf 'ok receipt --self-test (%s planted faults refused)\n' "${FAULTS}"
}

measure_coverage_pct() {
  py_bin="${PYTHON:-python3}"
  cov_tmp="$(mktemp)"
  if ! "${py_bin}" -m pytest -q --cov=labs --cov-branch --cov-fail-under=100 --cov-report="json:${cov_tmp}" >/dev/null; then
    rm -f "${cov_tmp}"
    err 'pytest coverage gate (<100% or test failure)'
    return 1
  fi
  cov_val="$("${py_bin}" - "${cov_tmp}" <<'PY'
import json, sys
with open(sys.argv[1], encoding="utf-8") as fh:
    data = json.load(fh)
print("{:.2f}".format(float(data["totals"]["percent_covered"])))
PY
)"
  rm -f "${cov_tmp}"
  printf '%s\n' "${cov_val}"
}

main() {
  mode='emit'
  out_dir=''
  only_demo=''
  workflow_ref="${GITHUB_WORKFLOW_REF:-}"

  while [ "$#" -gt 0 ]; do
    case "$1" in
      --self-test) mode='self-test'; shift ;;
      --out) [ "$#" -ge 2 ] || err '--out requires dir' || exit 1; out_dir="$2"; shift 2 ;;
      --demo) [ "$#" -ge 2 ] || err '--demo requires name' || exit 1; only_demo="$2"; shift 2 ;;
      --workflow-ref) [ "$#" -ge 2 ] || err '--workflow-ref requires value' || exit 1; workflow_ref="$2"; shift 2 ;;
      *) err "unknown argument: $1"; exit 1 ;;
    esac
  done

  if [ "${mode}" = self-test ]; then
    run_self_test
    exit 0
  fi

  [ -n "${out_dir}" ] || err '--out is required' || exit 1
  case "${out_dir}" in
    /*) ;;
    *) out_dir="$(pwd -P)/${out_dir}" ;;
  esac

  root="$(cd "$(dirname "$0")/.." && pwd)"
  cd "${root}" || exit 1

  git diff-index --quiet HEAD -- || err 'dirty working tree (tracked changes)' || exit 1
  untracked="$(git ls-files --others --exclude-standard)"
  [ -z "${untracked}" ] || err "untracked files in repo tree: ${untracked}" || exit 1

  commit="$(git rev-parse HEAD)"
  tree_sha="$(git rev-parse 'HEAD^{tree}')"

  pmat comply check --failures-only >/dev/null || err 'pmat comply check failed' || exit 1
  for cfile in contracts/*-v1.yaml; do
    [ -f "${cfile}" ] || err 'no contract files under contracts/' || exit 1
    pv validate -q "${cfile}" || err "pv validate failed: ${cfile}" || exit 1
  done
  sh scripts/falsifiers.sh >/dev/null || err 'scripts/falsifiers.sh failed' || exit 1
  cov_pct="$(measure_coverage_pct)" || exit 1

  emit_tree_receipts "${root}" "${out_dir}" "${only_demo}" "${commit}" "${tree_sha}" "${workflow_ref}" 'pass' "${cov_pct}" 'pass' 'yes'
}

main "$@"

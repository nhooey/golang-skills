#!/usr/bin/env bash
set -euo pipefail

usage() {
	cat <<'EOF'
Usage: compile-skills.sh [--repo <dir>] [--check]

Recompile all Go skills from sources/golang-*/ via agent-skills-citena,
merge per-skill check-fragments.yaml catalogs, compose linters/.golangci.yaml
via norma, and validate all check-fragments.yaml and .golangci.yaml outputs.

Options:
  --repo <dir>  Repository root (default: parent of tools/)
  --check       Verify checked-in outputs match a fresh build without writing
  --help        Show this help message
EOF
}

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
repo_root="$(cd -- "$script_dir/.." && pwd -P)"
check_mode="false"

while [ "$#" -gt 0 ]; do
	case "$1" in
	--repo)
		shift
		if [ "$#" -eq 0 ]; then
			printf 'Missing argument for --repo\n' >&2
			exit 2
		fi
		repo_root="$(cd -- "$1" && pwd -P)"
		;;
	--check)
		check_mode="true"
		;;
	--help)
		usage
		exit 0
		;;
	*)
		printf 'Unknown argument: %s\n' "$1" >&2
		usage >&2
		exit 2
		;;
	esac
	shift
done

work_dir="$(mktemp -d)"
cleanup() {
	rm -rf -- "$work_dir"
}
trap cleanup EXIT

out_root="$work_dir/out"
mkdir -p "$out_root/skills" "$out_root/meta" "$out_root/linters"

export GOLANGCI_LINT_CACHE="$work_dir/golangci-lint-cache"
export XDG_CACHE_HOME="$work_dir/xdg-cache"
mkdir -p "$GOLANGCI_LINT_CACHE" "$XDG_CACHE_HOME"

skills=()
for manifest in "$repo_root"/sources/golang-*/skill.yaml; do
	skill_dir="$(dirname -- "$manifest")"
	skills+=("$(basename -- "$skill_dir")")
done

if [ "${#skills[@]}" -eq 0 ]; then
	printf 'No skill manifests found under %s/sources/golang-*/skill.yaml\n' "$repo_root" >&2
	exit 1
fi

per_skill_fragments=()
for skill in "${skills[@]}"; do
	skill_src="$repo_root/sources/$skill"
	raw_dir="$work_dir/raw/$skill"
	mkdir -p "$raw_dir"

	agent-skills-citena verify \
		--project "$skill_src" \
		--strict \
		--no-drift \
		--public-only \
		--ablation-policy off

	agent-skills-citena build \
		--project "$skill_src" \
		--out "$raw_dir" \
		--all-profiles

	mkdir -p "$out_root/skills/$skill"
	cp -- "$raw_dir/SKILL.md" "$out_root/skills/$skill/SKILL.md"

	if [ -d "$raw_dir/model-tiers" ]; then
		mkdir -p "$out_root/skills/$skill/model-tiers"
		shopt -s nullglob
		for tier_file in "$raw_dir/model-tiers"/*.md; do
			cp -- "$tier_file" "$out_root/skills/$skill/model-tiers/$(basename -- "$tier_file")"
		done
		shopt -u nullglob
	fi

	mkdir -p "$out_root/meta/$skill"
	for meta_file in handbook.md provenance.yaml rationale.md; do
		if [ -f "$raw_dir/$meta_file" ]; then
			cp -- "$raw_dir/$meta_file" "$out_root/meta/$skill/$meta_file"
		fi
	done

	if [ ! -f "$raw_dir/linters/check-fragments.yaml" ]; then
		printf 'Expected %s/linters/check-fragments.yaml\n' "$raw_dir" >&2
		exit 1
	fi
	mkdir -p "$out_root/linters/$skill"
	cp -- "$raw_dir/linters/check-fragments.yaml" "$out_root/linters/$skill/check-fragments.yaml"
	per_skill_fragments+=("$out_root/linters/$skill/check-fragments.yaml")
done

yq eval-all \
	'. as $item ireduce ([]; . + $item.checks) | sort_by(.rule_id) | {"schema_version": "1.0", "catalog_id": "golang-skills", "checks": .}' \
	--output-format yaml \
	"${per_skill_fragments[@]}" >"$out_root/linters/check-fragments.yaml"

norma_args=(
	resolve
	--policy "$repo_root/linters/norma.yaml"
	--catalog "$out_root/linters/check-fragments.yaml"
	--out norma
)
if [ -n "${NORMA_HARNESS_SPECS:-}" ]; then
	norma_args+=(--harness-specs "$NORMA_HARNESS_SPECS")
fi
(
	cd -- "$work_dir"
	norma "${norma_args[@]}"
)

composed_golangci="$work_dir/norma/stages/nix-check/.golangci.yaml"
if [ ! -f "$composed_golangci" ]; then
	printf 'Expected norma to compose %s\n' "$composed_golangci" >&2
	exit 1
fi
cp -- "$composed_golangci" "$out_root/linters/.golangci.yaml"
if command -v yamlfmt >/dev/null 2>&1; then
	yamlfmt "$out_root/linters/.golangci.yaml"
fi

if [ -n "${NORMA_SCHEMAS:-}" ]; then
	schema_file="$NORMA_SCHEMAS/check-fragments.schema.json"
	if [ ! -f "$schema_file" ]; then
		printf 'Expected schema file at %s\n' "$schema_file" >&2
		exit 1
	fi
	check-jsonschema --schemafile "$schema_file" \
		"$out_root/linters/check-fragments.yaml" \
		"${per_skill_fragments[@]}"
fi

if command -v golangci-lint >/dev/null 2>&1; then
	golangci-lint config verify --config "$out_root/linters/.golangci.yaml"
fi

if [ "$check_mode" = "true" ]; then
	cp -- "$repo_root/linters/norma.yaml" "$out_root/linters/norma.yaml"
	status=0
	for subdir in skills meta linters; do
		if ! diff --recursive --unified --new-file "$repo_root/$subdir" "$out_root/$subdir"; then
			status=1
		fi
	done
	exit "$status"
fi

for skill in "${skills[@]}"; do
	rm -rf -- "$repo_root/skills/$skill" "$repo_root/meta/$skill" "$repo_root/linters/$skill"
	cp -R -- "$out_root/skills/$skill" "$repo_root/skills/$skill"
	cp -R -- "$out_root/meta/$skill" "$repo_root/meta/$skill"
	cp -R -- "$out_root/linters/$skill" "$repo_root/linters/$skill"
done

cp -- "$out_root/linters/check-fragments.yaml" "$repo_root/linters/check-fragments.yaml"
cp -- "$out_root/linters/.golangci.yaml" "$repo_root/linters/.golangci.yaml"

# Remove legacy v1 linter files if present.
for legacy_file in \
	"$repo_root/linters/check-fragments.json" \
	"$repo_root/linters/hook-triggers.json"; do
	if [ -e "$legacy_file" ]; then
		rm -- "$legacy_file"
	fi
done

.PHONY: setup audit test changelog syntax

setup:
	bash scripts/setup_hooks.sh

audit:
	bash scripts/repo_audit.sh

test:
	bash tests/test_workflow.sh

changelog:
	bash scripts/generate_changelog.sh

syntax:
	bash -n .githooks/* scripts/*.sh tests/*.sh

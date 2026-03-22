.PHONY: test test-sim lint check-cdc check-rdc synth-check coverage coverage-report pre-release

test-sim:
	./venv/bin/pytest sim/test/ -v --tb=short

test: test-sim

lint:
	bash test/lint/run_lint.sh

check-cdc:
	python3 test/lint/check_cdc.py

check-rdc:
	python3 test/lint/check_rdc.py

coverage:
	./venv/bin/pytest sim/test/ --cov=sim --cov-branch --cov-report=html --cov-report=term

coverage-report:
	@echo "Python coverage: htmlcov/index.html"
	@echo "Functional coverage: test_coverage_report.json"
	@[ -f test_coverage_report.json ] && python3 -c "import json; r=json.load(open('test_coverage_report.json')); [print(f'  {g}: {d[\"hit_count\"]}/{d[\"target\"]} ({d[\"coverage\"]})') for g,d in r.items()]" || echo "  No functional coverage data yet"

pre-release: test-sim lint check-cdc check-rdc
	@echo "=== Pre-release checks complete ==="

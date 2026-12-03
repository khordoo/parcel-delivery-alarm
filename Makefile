# PkgWatch shortcuts. The LaunchAgent already starts PkgWatch at login and restarts it
# if it crashes; these targets are for installing, checking and restarting by hand.

AGENT := gui/$(shell id -u)/com.pkgwatch.agent
DATA  := $(HOME)/Library/Application Support/PkgWatch
PORT  ?= 8787

.PHONY: help install uninstall start stop restart status open logs test run

help:
	@echo "make install    install + start the background service (runs at every login)"
	@echo "make status     is it running?"
	@echo "make open       open the web UI"
	@echo "make restart    restart (after changing the code)"
	@echo "make stop       stop until next login or 'make start'"
	@echo "make start      start it again"
	@echo "make logs       follow the log"
	@echo "make test       run the test suite"
	@echo "make run        run in the foreground instead (Ctrl-C to quit)"
	@echo "make uninstall  remove the background service (keeps your data)"

install:
	./scripts/install-launchagent.sh

uninstall:
	./scripts/uninstall-launchagent.sh

start:
	launchctl bootstrap gui/$$(id -u) $(HOME)/Library/LaunchAgents/com.pkgwatch.agent.plist 2>/dev/null || launchctl kickstart $(AGENT)
	@sleep 2; $(MAKE) --no-print-directory status

stop:
	launchctl bootout $(AGENT)

restart:
	launchctl kickstart -k $(AGENT)
	@sleep 2; $(MAKE) --no-print-directory status

status:
	@launchctl print $(AGENT) 2>/dev/null | grep -E "^\s*(state|pid) =" || echo "not running (try: make start, or make install)"
	@curl -fs -o /dev/null http://127.0.0.1:$(PORT)/ && echo "UI: http://127.0.0.1:$(PORT)/" || echo "UI not reachable"

open:
	open http://127.0.0.1:$(PORT)/

logs:
	tail -f "$(DATA)/pkgwatch.log"

test:
	PYTHONPATH=.:tests python3 -m unittest discover -s tests

run:
	python3 -m pkgwatch serve --port $(PORT) --open

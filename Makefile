.PHONY: work

# make work ISSUE=12          -> nowe okno tmux z Claude w dedykowanym worktree
# make work ISSUE=12 HERE=1   -> bez tmux, od razu w tym terminalu (exec)
work:
	@test -n "$(ISSUE)" || (echo "Użycie: make work ISSUE=<numer>" && exit 1)
	@./scripts/work.sh $(ISSUE) $(if $(HERE),--here,)

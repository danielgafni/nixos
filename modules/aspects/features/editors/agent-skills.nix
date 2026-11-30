# Agent-agnostic skills (agentskills.io format). ~/.agents/skills is read by
# pi, Codex and Cursor; Claude Code only reads ~/.claude/skills, so link both.
{
  den,
  inputs,
  lib,
  ...
}: let
  skills = {
    # technical-writing defers slop-pattern checks to unslop, so ship both.
    technical-writing = "${inputs.cursor-plugins}/pstack/skills/technical-writing";
    unslop = "${inputs.cursor-plugins}/pstack/skills/unslop";
  };
in {
  den.aspects.agent-skills.homeManager = {
    home.file =
      lib.concatMapAttrs (name: source: {
        ".agents/skills/${name}".source = source;
        ".claude/skills/${name}".source = source;
      })
      skills;
  };
}

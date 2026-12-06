import os
import subprocess
from ranger.api.commands import Command


class fzf_select(Command):
    """
    :fzf_select
    Find a file or directory using fd + fzf and jump to it.
    """

    def execute(self):
        if self.quantifier:
            cmd = "fd --type d --hidden --follow --exclude .git 2>/dev/null"
        else:
            cmd = "fd --hidden --follow --exclude .git 2>/dev/null"

        fzf = self.fm.execute_command(
            f"{cmd} | fzf +m --height=80% --border=sharp --prompt=' '",
            universal_newlines=True,
            stdout=subprocess.PIPE,
        )
        stdout, _ = fzf.communicate()
        if fzf.returncode == 0:
            selected = os.path.abspath(stdout.strip())
            if os.path.isdir(selected):
                self.fm.cd(selected)
            else:
                self.fm.select_file(selected)


class mkcd(Command):
    """
    :mkcd <dirname>
    Create a directory and immediately navigate into it.
    """

    def execute(self):
        from os.path import expanduser, join, lexists
        from os import makedirs

        dirname = join(self.fm.thisdir.path, expanduser(self.rest(1)))
        if not lexists(dirname):
            makedirs(dirname)
        self.fm.cd(dirname)

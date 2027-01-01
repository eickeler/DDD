// $Id$ -*- C++ -*-
// Shell commands

// Copyright (C) 1996 Technische Universitaet Braunschweig, Germany.
// Written by Andreas Zeller <zeller@gnu.org>.
// 
// This file is part of DDD.
// 
// DDD is free software; you can redistribute it and/or
// modify it under the terms of the GNU General Public
// License as published by the Free Software Foundation; either
// version 3 of the License, or (at your option) any later version.
// 
// DDD is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
// See the GNU General Public License for more details.
// 
// You should have received a copy of the GNU General Public
// License along with DDD -- see the file COPYING.
// If not, see <http://www.gnu.org/licenses/>.
// 
// DDD is the data display debugger.
// For details, see the DDD World-Wide-Web page, 
// `http://www.gnu.org/software/ddd/',
// or send a mail to the DDD developers <ddd@gnu.org>.

char shell_rcsid[] = 
    "$Id$";

#include "shell.h"

#include "ddd.h"
#include "AppData.h"
#include "environ.h"
#include "session.h"

#include <stdlib.h>
#include <iostream>

//-----------------------------------------------------------------------------
// Remote commands
//-----------------------------------------------------------------------------

// Host management
string gdb_host;		  // non-empty if separate host

bool remote_gdb()
{
    return !gdb_host.empty();
}

string sh_quote(string s)
{
    s.gsub('\'', "'\\''");
    return string('\'') + s + '\'';
}

string _sh_command(string command, bool force_local, bool forward_x11,
		   bool remote_tty)
{
    if (force_local || !remote_gdb())
    {
	if (command.empty())
	    return "";
	return "/bin/sh -c " + sh_quote(command);
    }

    string rsh = app_data.ssh_command;
    string settings = set_environment_command();

    // forward X11
    if (forward_x11 && !rsh.contains(" -X") && !rsh.contains(" -Y") && !rsh.contains(" -x"))
	rsh += " -X";

    // reuse SSH connection
    // A Unix socket path has at most 107 characters;
    // ssh expands %C to 40 and adds a 17-character temporary suffix.
    if (!rsh.contains("Control"))
    {
	string dir = session_state_dir();
	if (dir.length() + 5 + 40 + 17 <= 107)
	    rsh += " -o ControlMaster=auto -o ControlPersist=60 -o ControlPath=" + sh_quote(dir + "/ssh-%C");
    }

    // Give COMMAND a terminal on the remote host.  `-tt' works
    // even if our side is no terminal.  Our terminal is raw then,
    // so `^C' reaches the remote command.  `-e none' keeps ssh
    // from taking `~' at the start of a line for an escape.
    if (remote_tty)
	rsh += " -tt -e none";

    const string login = app_data.debugger_host_login;
    if (!login.empty())
	rsh += " -l " + login;

    rsh += " " + gdb_host;

    if (!command.empty())
	rsh += " /bin/sh -c " + sh_quote(sh_quote(settings + command));

    return rsh;
}

string sh_command(const string& command, bool force_local, bool forward_x11)
{
    string ret = _sh_command(command, force_local, forward_x11);
    dddlog << "+  " << ret << "\n";
    dddlog.flush();
    return ret;
}

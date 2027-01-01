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

#ifndef _DDD_shell_h
#define _DDD_shell_h

#include "base/strclass.h"

// Command management
extern bool remote_gdb();
// Like sh_command(); if remote_tty is set, command gets a terminal
// on the remote host.
extern string _sh_command(string command = "", 
			  bool force_local = false,
			  bool forward_x11 = false,
			  bool remote_tty = false);

// Return a shell command running COMMAND (on the remote host, if any).
// If FORWARD_X11 is set, COMMAND may open windows on our display
// (with ssh, this requests X11 forwarding).
extern string sh_command(const string& command = "", bool force_local = false,
			 bool forward_x11 = false);
extern string sh_quote(string s);

// Host management
extern string gdb_host;		  // non-empty if separate host

#endif // _DDD_shell_h
// DON'T ADD ANYTHING BEHIND THIS #endif

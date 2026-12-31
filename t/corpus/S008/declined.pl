my ( $path, $t, $files, $dest, @list, $x, $cmd, @a, $host, $prog );
system "rm '$path'"; # expect: S008
system "make $t 2>&1"; # expect: S008
system "cp @$files $dest"; # expect: S008
system "prog --in=@list"; # expect: S008
system "a $x" || die; # expect: S008
system "$cmd"; # expect: S008
system "${x} y"; # expect: S008
system ". $x"; # expect: S008
system "FOO=$x make"; # expect: S008
system "cp a	b $x"; # expect: S008 - a literal tab
system "rm $ x"; # expect: S008 - $ x is $x
system "exec $x y"; # expect: S008
system "cp $::src $x"; # expect: S008 - a $ followed by : trips the bare $ check
system # expect: S008
    "cp a
$x";
system "sh -c $cmd"; # expect: S008
system "sudo /bin/sh -c $x"; # expect: S008
system "bash.exe -c $x"; # expect: S008 - .exe suffix is ignored when matching a shell
system "/bin/SH -c $x"; # expect: S008 - shell name in any case
system "pwsh -c $x"; # expect: S008 - PowerShell is a shell
system "wsl $x y"; # expect: S008 - wsl runs its args through a shell
system 1, "sh -c $x"; # expect: S008 - shell after the Win32 spawn flag
system "ssh $host $x"; # expect: S008
system "$prog -v"; # expect: S008
system "ls @a"; # expect: S008 - one word besides @a

{ lib, monitors }:
lib.imap0 (index: output: {
    inherit output;
    workspaces = lib.range (index * 5 + 1) (index * 5 + 5);
}) (if monitors == [ ] then [ "" ] else map (monitor: monitor.output) monitors)

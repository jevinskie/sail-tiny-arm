$include <elf.sail>

val main : unit -> unit effect {configuration, escape, undef, wreg, rreg, rmem, wmem}


function main() = {
  var first = false;
  while true do {
    if first == true then {
        print("fasafs asf\n");
        first = false;
    };
  }
}

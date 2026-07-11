(* demo.sml - look up UTC offsets, DST status, and abbreviations for a
   fixed set of zones at two fixed civil instants (a July date under DST and
   a January date under standard time). No system clock is read, so output
   is identical on every run and both compilers. *)

structure Tz = Tzdb

val summer = { year = 2024, month = 7, day = 4, hour = 12, minute = 0 }
val winter = { year = 2024, month = 1, day = 15, hour = 12, minute = 0 }

val () = print "=== sml-tzdb demo ===\n\n"

val () = print ("known zones     = " ^ Int.toString (List.length (Tz.listZones ())) ^ "\n")
val () = print ("knownZone \"Asia/Tokyo\"   = " ^ Bool.toString (Tz.knownZone "Asia/Tokyo") ^ "\n")
val () = print ("knownZone \"Mars/Olympus\" = " ^ Bool.toString (Tz.knownZone "Mars/Olympus") ^ "\n")

val zones = ["UTC", "America/New_York", "America/Los_Angeles",
             "Europe/London", "Europe/Berlin", "Asia/Kolkata", "Asia/Tokyo"]

fun report label instant =
  let
    val () = print ("\n-- " ^ label ^ " --\n")
    fun row z =
      print ("  " ^ z ^ String.implode (List.tabulate
                       (Int.max (1, 20 - String.size z), fn _ => #" "))
             ^ "offset=" ^ Tz.utcOffset z instant
             ^ "  (" ^ Int.toString (Tz.offsetMinutes z instant) ^ " min)"
             ^ "  dst=" ^ Bool.toString (Tz.isDst z instant)
             ^ "  abbr=" ^ Tz.abbreviation z instant ^ "\n")
  in
    List.app row zones
  end

val () = report "2024-07-04 12:00 (northern-hemisphere summer)" summer
val () = report "2024-01-15 12:00 (northern-hemisphere winter)" winter

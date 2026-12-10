let scientific_3 value =
  let negative = Z.sign value < 0 in
  let digits = Z.to_string (Z.abs value) in
  let length = String.length digits in
  let exponent = ref (length - 1) in
  let leading = String.sub digits 0 (min 3 length) in
  let padded = leading ^ String.make (3 - String.length leading) '0' in
  let significand = ref (int_of_string padded) in
  if length > 3 && digits.[3] >= '5' then incr significand;
  if !significand = 1000 then (
    significand := 100;
    incr exponent);
  Printf.sprintf "%s%d.%02de%+d" (if negative then "-" else "")
    (!significand / 100) (!significand mod 100) !exponent

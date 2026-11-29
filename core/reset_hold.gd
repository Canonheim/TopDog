extends RefCounted
const SECONDS:=3.0
var elapsed:=0.0
var latched:=false
func tick(held: bool,eligible: bool,dt: float) -> bool:
 if not held:elapsed=0.0;latched=false;return false
 if not eligible or latched:elapsed=0.0;return false
 elapsed=minf(SECONDS,elapsed+maxf(dt,0.0))
 if elapsed+0.000001>=SECONDS:elapsed=0.0;latched=true;return true
 return false
func remaining() -> int:
 return maxi(1,ceili(SECONDS-elapsed))

// Breach - code/modules/spells/spell_types/wizard/kinesis/breach.dm
var/breach_name = "Breach"
var/breach_desc = "Surrounds a 3x3 area with kinetic force. After a moment, force bursts up from the ground, striking at everyone and leaving them Vulnerable."
var/breach_invocation = "Effringe!"
var/breach_no_sight = "I can't cast where I can't see!"
var/breach_antimagic = "The arcyne force dissipates around [target]!"
var/breach_guarded = "[target] stands firm against the breach!"
var/breach_hit_self = "Force bursts up beneath me!"

// Kinetic Pulse - code/modules/spells/spell_types/wizard/kinesis/kinetic_pulse.dm
var/pulse_name = "Kinetic Pulse"
var/pulse_desc = "Gather force around yourself or a fellowship member. After a moment it bursts outward, striking everyone else nearby and knocking them back a step."
var/pulse_invocation = "Pelle!"
var/pulse_bad_target = "That is not a valid target!"
var/pulse_not_fellowship = "[target] shares no bond with me!"
var/pulse_antimagic = "The arcyne force dissipates around [target]!"
var/pulse_guarded = "[target] stands firm against the pulse!"
var/pulse_hit_self = "A pulse of force throws me back!"

// Empowered Strike - code/modules/spells/spell_types/wizard/kinesis/empower_ally.dm
// The status it applies is Spellblade's, shared with Empower Weapon, so its alert, glow and hit lines are not Kinesis text.
var/empower_name = "Empowered Strike"
var/empower_desc = "Drive force into an ally's next strike. It cannot be parried or dodged. Cannot be cast on yourself."
var/empower_invocation = "Impelle!"
var/empower_bad_target = "That is not a valid target!"
var/empower_already = "[target]'s next strike is already empowered!"
var/empower_target_msg = "Force gathers behind my next strike."
var/empower_caster_msg = "I drive force into [target]'s next strike."

// Restore Defense (Kinesis) - code/modules/spells/spell_types/wizard/augmentation/restore_defense.dm
// Subtype of the shared Restore Defense; all text is inherited. The shared desc still says it clears a "feint", which is now stale.
var/restore_desc = "Uses arcyne energy to restore an ally's defenses, clearing away any exposure, vulnerability or feint they may have suffered. Cannot be cast on yourself."

// Bombardment - code/modules/spells/spell_types/wizard/kinesis/bombardment.dm
var/bombardment_name = "Bombardment"
var/bombardment_desc = "Rain breaches down across a wide area. Each strikes a 3x3 area after a moment and leaves those struck Vulnerable. No one is struck more than once."
var/bombardment_invocation = "Effringe Omnia!"
var/bombardment_no_sight = "I can't cast where I can't see!"
var/bombardment_announce = "Force gathers in the air above!"

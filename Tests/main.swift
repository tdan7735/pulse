import Foundation
precondition(pulse_remaining(84)==16)
precondition(pulse_remaining(-1) == -1)
let data = try Codex.fetch()
precondition(!data.rows.isEmpty)
print(data.rows.map { ($0.minutes,$0.left) })

# Team jobs: fire, police and more

Owner, 2 Jan 2027: "firefighter job should be played with an team, cuz i want there to be a community around the game. police too, and more"

Must fit his older rule (26 Dec): fun with ONE player; other players only add to it.

## Design (step 1)
- **Big fire:** one in the city at a time, orange flames want water, blue ones powder, and a gas bottle has to stay cool. Together: one each. Alone: it grows and burns slower, so one person can do it.
- **Team pay:** everybody who helped is paid in full, and 25% more for each helper beside him (at most 75%). Nobody loses anything by helping.
- **Radio:** four fixed phrases to the own department, works without chat and in Burmese. "Need help" puts a beating sign on the team's map for a minute. Only there when a team mate is in the server.
- **Police:** two cars behind a robber stop him faster; officers within 60 studs share an arrest, with the same team bonus.
- **Power:** after a big fire the street box is broken: a call for the electricians.
- **Everybody** sees a big fire on the map, so others want to join.

Studied: Liberty County and Emergency Hamburg (a team = other tools plus one radio), Deep Rock Galactic (fixed signals instead of chat).

## Built (2 Jan)
`shared/CrewData`, `server/Crew`, `client/CrewClient`; off switch `Config.Jobs.Crew`. Simulated big fire: alone 38 s and $848; two people 13 s and $1,114 each; four people 4 s and $1,641 each. So one player can do it, a team earns more. Seen alone in a Play; the radio, the team sign on the map and a chase with two police cars were not seen with two real players.

# Input is the set of candidates for one lookup. A connection name and a
# hostname can both change without changing the admitted target.
def identity: [.cloud, .region, .deployment, .member, .machine];
($original | identity) as $expected |
all($expected[]; type == "string" and length > 0) and
(map(identity) | unique) == [$expected]

__precompile__()

module rules
    # Transferred functions
    transfer = Dict(
        "Outdoor5__transferred" => (x,y) -> (x["Outdoor5__volume"] <= y["Outdoor5__post-transfer"]),
        "Outdoor4__transferred" => (x,y) -> (x["Outdoor4__volume"] <= y["Outdoor4__post-transfer"]),
        "Outdoor3__transferred" => (x,y) -> (x["Outdoor3__volume"] <= y["Outdoor3__post-transfer"]),
        "Outdoor2__transferred" => (x,y) -> (x["Outdoor2__volume"] <= y["Outdoor2__post-transfer"]),
        "Outdoor1__transferred" => (x,y) -> (x["Outdoor1__volume"] <= y["Outdoor1__post-transfer"]),
        "Clean6__transferred" => (x,y) -> (x["Clean6__volume"] <= y["Clean6__post-transfer"]),
        "Clean5__transferred" => (x,y) -> (x["Clean5__volume"] <= y["Clean5__post-transfer"]),
        "Clean4__transferred" => (x,y) -> (x["Clean4__volume"] <= y["Clean4__post-transfer"]),
        "Clean3__transferred" => (x,y) -> (x["Clean3__volume"] <= y["Clean3__post-transfer"]),
        "Clean2__transferred" => (x,y) -> (x["Clean2__volume"] <= y["Clean2__post-transfer"]),
        "Clean1__transferred" => (x,y) -> (x["Clean1__volume"] <= y["Clean1__post-transfer"]),
        "G6__transferred" => (x,y) -> (x["G6__volume"] <= y["G6__post-transfer"]),
        "G5__transferred" => (x,y) -> (x["G5__volume"] <= y["G5__post-transfer"]),
        "G4__transferred" => (x,y) -> (x["G4__volume"] <= y["G4__post-transfer"]),
        "G3__transferred" => (x,y) -> (x["G3__volume"] <= y["G3__post-transfer"]),
        "G2__transferred" => (x,y) -> (x["G2__volume"] <= y["G2__post-transfer"]),
        "G1__transferred" => (x,y) -> (x["G1__volume"] <= y["G1__post-transfer"])
    )
    dilute = Dict(
        "G1" => (x,y) -> (x["G1__diluted"] < y["G1__post-dilution"]),
        "G2" => (x,y) -> (x["G2__diluted"] < y["G2__post-dilution"] && x["G1__transferred"]),
        "G3" => (x,y) -> (x["G3__diluted"] < y["G3__post-dilution"] && x["G2__transferred"]),
        "G4" => (x,y) -> (x["G4__diluted"] < y["G4__post-dilution"] && x["G3__transferred"]),
        "G5" => (x,y) -> (x["G5__diluted"] < y["G5__post-dilution"] && x["G4__transferred"]),
        "G6" => (x,y) -> (x["G6__diluted"] < y["G6__post-dilution"] && x["G5__transferred"]),
        "Clean1" => (x,y) -> (x["Clean1__diluted"] < y["Clean1__post-dilution"] && x["G5__transferred"]),
        "Clean2" => (x,y) -> (x["Clean2__diluted"] < y["Clean2__post-dilution"] && x["Clean1__transferred"]),
        "Clean3" => (x,y) -> (x["Clean3__diluted"] < y["Clean3__post-dilution"] && x["Clean2__transferred"]),
        "Clean4" => (x,y) -> (x["Clean4__diluted"] < y["Clean4__post-dilution"] && x["Clean3__transferred"]),
        "Clean5" => (x,y) -> (x["Clean5__diluted"] < y["Clean5__post-dilution"] && x["Clean4__transferred"]),
        "Clean6" => (x,y) -> (x["Clean6__diluted"] < y["Clean6__post-dilution"] && x["Clean5__transferred"]),
        "Outdoor1" => (x,y) -> (x["Outdoor1__diluted"] < y["Outdoor1__post-dilution"] && x["Clean5__transferred"]),
        "Outdoor2" => (x,y) -> (x["Outdoor2__diluted"] < y["Outdoor2__post-dilution"] && x["Outdoor1__transferred"]),
        "Outdoor3" => (x,y) -> (x["Outdoor3__diluted"] < y["Outdoor3__post-dilution"] && x["Outdoor2__transferred"]),
        "Outdoor4" => (x,y) -> (x["Outdoor4__diluted"] < y["Outdoor4__post-dilution"] && x["Outdoor3__transferred"]),
        "Outdoor5" => (x,y) -> (x["Outdoor5__diluted"] < y["Outdoor5__post-dilution"] && x["Outdoor4__transferred"])
    )
    gate = Dict(
        "G1__G2" => (x,y) -> (x["G1__volume"] > y["G1__post-transfer"] && !x["G1__transferred"]&& x["G2__transferred"]),
        "G2__G3" => (x,y) -> (x["G2__volume"] > y["G2__post-transfer"] && !x["G2__transferred"]&& x["G3__transferred"]),
        "G3__G4" => (x,y) -> (x["G3__volume"] > y["G3__post-transfer"] && !x["G3__transferred"]&& x["G4__transferred"]),
        "G4__G5" => (x,y) -> (x["G4__volume"] > y["G4__post-transfer"] && !x["G4__transferred"]&& x["G5__transferred"]),
        "G5__G6" => (x,y) -> (x["G5__volume"] > y["G5__post-transfer"] && !x["G5__transferred"]&& x["G6__transferred"]),
        "G6__Clean1" => (x,y) -> (x["G6__volume"] > y["G6__post-transfer"] && !x["G6__transferred"]&& x["Clean1__transferred"]),
        "Clean1__Clean2" => (x,y) -> (x["Clean1__volume"] > y["Clean1__post-transfer"] && !x["Clean1__transferred"] && x["Clean2__transferred"]),
        "Clean2__Clean3" => (x,y) -> (x["Clean2__volume"] > y["Clean2__post-transfer"] && !x["Clean2__transferred"] && x["Clean3__transferred"]),
        "Clean3__Clean4" => (x,y) -> (x["Clean3__volume"] > y["Clean3__post-transfer"] && !x["Clean3__transferred"] && x["Clean4__transferred"]),
        "Clean4__Clean5" => (x,y) -> (x["Clean4__volume"] > y["Clean4__post-transfer"] && !x["Clean4__transferred"] && x["Clean5__transferred"]),
        "Clean5__Clean6" => (x,y) -> (x["Clean5__volume"] > y["Clean5__post-transfer"] && !x["Clean5__transferred"] && x["Clean6__transferred"]),
        "Clean6__Outdoor1" => (x,y) -> (x["Clean6__volume"] > y["Clean6__post-transfer"] && !x["Clean6__transferred"] && x["Outdoor1__transferred"]),
        "Outdoor1__Outdoor2" => (x,y) -> (x["Outdoor1__volume"] > y["Outdoor1__post-transfer"] && !x["Outdoor1__transferred"] && x["Outdoor2__transferred"]),
        "Outdoor2__Outdoor3" => (x,y) -> (x["Outdoor2__volume"] > y["Outdoor2__post-transfer"] && !x["Outdoor2__transferred"] && x["Outdoor3__transferred"]),
        "Outdoor3__Outdoor4" => (x,y) -> (x["Outdoor3__volume"] > y["Outdoor3__post-transfer"] && !x["Outdoor3__transferred"] && x["Outdoor4__transferred"]),
        "Outdoor4__Outdoor5" => (x,y) -> (x["Outdoor4__volume"] > y["Outdoor4__post-transfer"] && !x["Outdoor4__transferred"] && x["Outdoor5__transferred"]),
        "Outdoor5__harvester" => (x,y) -> (x["Outdoor5__volume"] > y["Outdoor5__post-transfer"] && !x["Outdoor5__transferred"])
        )
    bleed = Dict(
        "Outdoor5__harvester" => (x,y) -> (x["Outdoor5__volume"] > y["Outdoor5__post-transfer"] && !x["Outdoor5__transferred"]),
        "Outdoor4__Outdoor5" => (x,y) -> (x["Outdoor4__volume"] > y["Outdoor4__post-transfer"] && !x["Outdoor4__transferred"]),
        "Outdoor3__Outdoor4"  => (x, y) -> (x["Outdoor3__volume"] > y["Outdoor3__post-transfer"] && !x["Outdoor3__transferred"]),
        "Outdoor2__Outdoor3"  => (x, y) -> (x["Outdoor2__volume"] > y["Outdoor2__post-transfer"] && !x["Outdoor2__transferred"]),
        "Outdoor1__Outdoor2"  => (x, y) -> (x["Outdoor1__volume"] > y["Outdoor1__post-transfer"] && !x["Outdoor1__transferred"]),
        "Clean6__Outdoor1" => (x,y) -> (x["Clean6__volume"] > y["Clean6__post-transfer"] && !x["Clean6__transferred"]),
        "Clean5__Clean6" => (x,y) -> (x["Clean5__volume"] > y["Clean5__post-transfer"] && !x["Clean5__transferred"]),
        "Clean4__Clean5" => (x,y) -> (x["Clean4__volume"] > y["Clean4__post-transfer"] && !x["Clean4__transferred"]),
        "Clean3__Clean4" => (x,y) -> (x["Clean3__volume"] > y["Clean3__post-transfer"] && !x["Clean3__transferred"]),
        "Clean2__Clean3" => (x, y) -> (x["Clean2__volume"] > y["Clean2__post-transfer"] && !x["Clean2__transferred"]),
        "Clean1__Clean2" => (x, y) -> (x["Clean1__volume"] > y["Clean1__post-transfer"] && !x["Clean1__transferred"]),
        "G6__Clean1" => (x,y) -> (x["G6__volume"] > y["G6__post-transfer"] && !x["G6__transferred"]),
        "G5__G6" => (x,y) -> (x["G5__volume"] > y["G5__post-transfer"] && !x["G5__transferred"]&& x["G6__transferred"]),
        "G4__G5" => (x, y) -> (x["G4__volume"] > y["G4__post-transfer"] && !x["G4__transferred"]),
        "G3__G4" => (x, y) -> (x["G3__volume"] > y["G3__post-transfer"] && !x["G3__transferred"]),
        "G2__G3" => (x, y) -> (x["G2__volume"] > y["G2__post-transfer"] && !x["G2__transferred"]),
        "G1__G2" => (x, y) -> (x["G1__volume"] > y["G1__post-transfer"] && !x["G1__transferred"])
    )

    dilution_post_bleeding = Dict(
        "G1" => (x,y) -> (x["G1__diluted"] < y["G1__post-dilution"] && x["G1__transferred"]),
        "G2" => (x,y) -> (x["G2__diluted"] < y["G2__post-dilution"] && x["G2__transferred"]),
        "G3" => (x,y) -> (x["G3__diluted"] < y["G3__post-dilution"] && x["G3__transferred"]),
        "G4" => (x,y) -> (x["G4__diluted"] < y["G4__post-dilution"] && x["G4__transferred"]),
        "G5" => (x,y) -> (x["G5__diluted"] < y["G5__post-dilution"] && x["G5__transferred"]),
        "G6" => (x,y) -> (x["G6__diluted"] < y["G6__post-dilution"] && x["G6__transferred"]),
        "Clean1" => (x,y) -> (x["Clean1__diluted"] < y["Clean1__post-dilution"] && x["Clean1__transferred"]),
        "Clean2" => (x,y) -> (x["Clean2__diluted"] < y["Clean2__post-dilution"] && x["Clean2__transferred"]),
        "Clean3" => (x,y) -> (x["Clean3__diluted"] < y["Clean3__post-dilution"] && x["Clean3__transferred"]),
        "Clean4" => (x,y) -> (x["Clean4__diluted"] < y["Clean4__post-dilution"] && x["Clean4__transferred"]),
        "Clean5" => (x,y) -> (x["Clean5__diluted"] < y["Clean5__post-dilution"] && x["Clean5__transferred"]),
        "Clean6" => (x,y) -> (x["Clean6__diluted"] < y["Clean6__post-dilution"] && x["Clean6__transferred"]),
        "Outdoor1" => (x,y) -> (x["Outdoor1__diluted"] < y["Outdoor1__post-dilution"] && x["Outdoor1__transferred"]),
        "Outdoor2" => (x,y) -> (x["Outdoor2__diluted"] < y["Outdoor2__post-dilution"] && x["Outdoor2__transferred"]),
        "Outdoor3" => (x,y) -> (x["Outdoor3__diluted"] < y["Outdoor3__post-dilution"] && x["Outdoor3__transferred"]),
        "Outdoor4" => (x,y) -> (x["Outdoor4__diluted"] < y["Outdoor4__post-dilution"] && x["Outdoor3__transferred"]),
        "Outdoor5" => (x,y) -> (x["Outdoor5__diluted"] < y["Outdoor5__post-dilution"] && x["Outdoor4__transferred"] && x["Outdoor1__transferred"])
    )
end
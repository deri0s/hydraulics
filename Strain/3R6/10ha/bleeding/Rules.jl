__precompile__()

module rules
    # Transferred functions
    transfer = Dict(
        "Outdoor3__transferred" => (x,y) -> (x["Outdoor3__volume"] <= y["Outdoor3__post-transfer"]),
        "Outdoor2__transferred" => (x,y) -> (x["Outdoor2__volume"] <= y["Outdoor2__post-transfer"]),
        "Outdoor1__transferred" => (x,y) -> (x["Outdoor1__volume"] <= y["Outdoor1__post-transfer"]),
        "Clean3__transferred" => (x,y) -> (x["Clean3__volume"] <= y["Clean3__post-transfer"]),
        "Clean2__transferred" => (x,y) -> (x["Clean2__volume"] <= y["Clean2__post-transfer"]),
        "Clean1__transferred" => (x,y) -> (x["Clean1__volume"] <= y["Clean1__post-transfer"]),
        "G4__transferred" => (x,y) -> (x["G4__volume"] <= y["G4__post-transfer"]),
        "G3__transferred" => (x,y) -> (x["G3__volume"] <= y["G3__post-transfer"]),
        "G2__transferred" => (x,y) -> (x["G2__volume"] <= y["G2__post-transfer"]),
        "G1__transferred" => (x,y) -> (x["G1__volume"] <= y["G1__post-transfer"]),
        "G0__transferred" => (x,y) -> (x["G0__volume"] <= y["G0__post-transfer"])
    )
    # Gate rules
    gate = Dict(
        "Outdoor3__harvester"  => (x, y) -> (x["Outdoor3__volume"] > y["Outdoor3__post-transfer"] && !x["Outdoor3__transferred"]),
        "Outdoor2__Outdoor3"  => (x, y) -> (x["Outdoor2__volume"] > y["Outdoor2__post-transfer"] && !x["Outdoor2__transferred"] && x["Outdoor3__transferred"]),
        "Outdoor1__Outdoor2"  => (x, y) -> (x["Outdoor1__volume"] > y["Outdoor1__post-transfer"] && !x["Outdoor1__transferred"] && x["Outdoor2__transferred"]),
        "Clean3__Outdoor1" => (x, y) -> (x["Clean3__volume"] > y["Clean3__post-transfer"] && !x["Clean3__transferred"] && x["Outdoor1__transferred"]),
        "Clean2__Clean3" => (x, y) -> (x["Clean2__volume"] > y["Clean2__post-transfer"] && !x["Clean2__transferred"] && x["Clean3__transferred"]),
        "Clean1__Clean2" => (x, y) -> (x["Clean1__volume"] > y["Clean1__post-transfer"] && !x["Clean1__transferred"] && x["Clean2__transferred"]),
        "G4__Clean1" => (x, y) -> (x["G4__volume"] > y["G4__post-transfer"] && !x["G4__transferred"] && x["Clean1__transferred"]),
        "G3__G4" => (x, y) -> (x["G3__volume"] > y["G3__post-transfer"] && !x["G3__transferred"] && x["G4__transferred"]),
        "G2__G3" => (x, y) -> (x["G2__volume"] > y["G2__post-transfer"] && !x["G2__transferred"] && x["G3__transferred"]),
        "G1__G2" => (x, y) -> (x["G1__volume"] > y["G1__post-transfer"] && !x["G1__transferred"] && x["G2__transferred"]),
        "G0__G1" => (x, y) -> (x["G0__volume"] > y["G0__post-transfer"] && !x["G0__transferred"] && x["G1__transferred"])
    )
    # Bleeding Gate Rules
    bleed = Dict(
        "Outdoor3__harvester"  => (x, y) -> (x["Outdoor3__volume"] > y["Outdoor3__post-transfer"] && !x["Outdoor3__transferred"]),
        "Outdoor2__Outdoor3"  => (x, y) -> (x["Outdoor2__volume"] > y["Outdoor2__post-transfer"] && !x["Outdoor2__transferred"]),
        "Outdoor1__Outdoor2"  => (x, y) -> (x["Outdoor1__volume"] > y["Outdoor1__post-transfer"] && !x["Outdoor1__transferred"]),
        "Clean3__Outdoor1" => (x, y) -> (x["Clean3__volume"] > y["Clean3__post-transfer"] && !x["Clean3__transferred"]),
        "Clean2__Clean3" => (x, y) -> (x["Clean2__volume"] > y["Clean2__post-transfer"] && !x["Clean2__transferred"]),
        "Clean1__Clean2" => (x, y) -> (x["Clean1__volume"] > y["Clean1__post-transfer"] && !x["Clean1__transferred"]),
        "G4__Clean1" => (x, y) -> (x["G4__volume"] > y["G4__post-transfer"] && !x["G4__transferred"]),
        "G3__G4" => (x, y) -> (x["G3__volume"] > y["G3__post-transfer"] && !x["G3__transferred"]),
        "G2__G3" => (x, y) -> (x["G2__volume"] > y["G2__post-transfer"] && !x["G2__transferred"]),
        "G1__G2" => (x, y) -> (x["G1__volume"] > y["G1__post-transfer"] && !x["G1__transferred"]),
        "G0__G1" => (x, y) -> (x["G0__volume"] > y["G0__post-transfer"] && !x["G0__transferred"])
    )
    # Dilution rules
    dilute = Dict(
        "Outdoor3" => (x,y) -> (x["Outdoor3__diluted"] < y["Outdoor3__post-dilution"] && x["Outdoor2__transferred"]),
        "Outdoor2" => (x,y) -> (x["Outdoor2__diluted"] < y["Outdoor2__post-dilution"] && x["Outdoor1__transferred"]),
        "Outdoor1" => (x,y) -> (x["Outdoor1__diluted"] < y["Outdoor1__post-dilution"] && x["Clean3__transferred"]),
        "Clean3" => (x,y) -> (x["Clean3__diluted"] < y["Clean3__post-dilution"] && x["Clean2__transferred"]),
        "Clean2" => (x,y) -> (x["Clean2__diluted"] < y["Clean2__post-dilution"] && x["Clean1__transferred"]),
        "Clean1" => (x,y) -> (x["Clean1__diluted"] < y["Clean1__post-dilution"] && x["G4__transferred"]),
        "G4" => (x,y) -> (x["G4__diluted"] < y["G4__post-dilution"] && x["G3__transferred"]),
        "G3" => (x,y) -> (x["G3__diluted"] < y["G3__post-dilution"] && x["G2__transferred"]),
        "G2" => (x,y) -> (x["G2__diluted"] < y["G2__post-dilution"] && x["G1__transferred"]),
        "G1" => (x,y) -> (x["G1__diluted"] < y["G1__post-dilution"] && x["G0__transferred"]),
        "G0" => (x,y) -> (x["G0__diluted"] < y["G0__post-dilution"] && x["bags__transferred"])
    )
    # Dilution post-bleeding rules
    dilution_post_bleeding = Dict(
        "Outdoor3__dilute" => (x,y) -> (x["Outdoor3__diluted"] < y["Outdoor3__post-dilution"] && x["Outdoor3__transferred"]),
        "Outdoor2__dilute" => (x,y) -> (x["Outdoor2__diluted"] < y["Outdoor2__post-dilution"] && x["Outdoor3__transferred"]),
        "Outdoor1__dilute" => (x,y) -> (x["Outdoor1__diluted"] < y["Outdoor1__post-dilution"] && x["Outdoor3__transferred"]),
        "Clean3__dilute" => (x,y) -> (x["Clean3__diluted"] < y["Clean3__post-dilution"] && x["Outdoor3__transferred"]),
        "Clean2__dilute" => (x,y) -> (x["Clean2__diluted"] < y["Clean2__post-dilution"] && x["Outdoor3__transferred"]),
        "Clean1__dilute" => (x,y) -> (x["Clean1__diluted"] < y["Clean1__post-dilution"] && x["Outdoor3__transferred"]),
        "G4__dilute" => (x,y) -> (x["G4__diluted"] < y["G4__post-dilution"] && x["Outdoor3__transferred"]),
        "G3__dilute" => (x,y) -> (x["G3__diluted"] < y["G3__post-dilution"] && x["Outdoor3__transferred"]),
        "G2__dilute" => (x,y) -> (x["G2__diluted"] < y["G2__post-dilution"] && x["Outdoor3__transferred"]),
        "G1__dilute" => (x,y) -> (x["G1__diluted"] < y["G1__post-dilution"] && x["Outdoor3__transferred"]),
        "G0__dilute" => (x,y) -> (x["G0__diluted"] < y["G0__post-dilution"] && x["Outdoor3__transferred"])
    )
end

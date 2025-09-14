__precompile__()

module rules
    # Transferred functions
    transfer = Dict(
        "Outdoor5_1__transferred" => (x,y) -> (x["Outdoor5_1__volume"] <= y["Outdoor5_1__post-transfer"]),
        "Outdoor5_2__transferred" => (x,y) -> (x["Outdoor5_2__volume"] <= y["Outdoor5_2__post-transfer"]),
        "Outdoor5_3__transferred" => (x,y) -> (x["Outdoor5_3__volume"] <= y["Outdoor5_3__post-transfer"]),
        "Outdoor5_4__transferred" => (x,y) -> (x["Outdoor5_4__volume"] <= y["Outdoor5_4__post-transfer"]),
        "Outdoor5_5__transferred" => (x,y) -> (x["Outdoor5_5__volume"] <= y["Outdoor5_5__post-transfer"]),
        "Outdoor5_6__transferred" => (x,y) -> (x["Outdoor5_6__volume"] <= y["Outdoor5_6__post-transfer"]),
        "Outdoor4_1__transferred" => (x,y) -> (x["Outdoor4_1__volume"] <= y["Outdoor4_1__post-transfer"]),
        "Outdoor4_2__transferred" => (x,y) -> (x["Outdoor4_2__volume"] <= y["Outdoor4_2__post-transfer"]),
        "Outdoor3__transferred" => (x,y) -> (x["Outdoor3__volume"] <= y["Outdoor3__post-transfer"]),
        "Outdoor2__transferred" => (x,y) -> (x["Outdoor2__volume"] <= y["Outdoor2__post-transfer"]),
        "Outdoor1__transferred" => (x,y) -> (x["Outdoor1__volume"] <= y["Outdoor1__post-transfer"]),
        "Clean5__transferred" => (x,y) -> (x["Clean5__volume"] <= y["Clean5__post-transfer"]),
        "Clean4__transferred" => (x,y) -> (x["Clean4__volume"] <= y["Clean4__post-transfer"]),
        "Clean3__transferred" => (x,y) -> (x["Clean3__volume"] <= y["Clean3__post-transfer"]),
        "Clean2__transferred" => (x,y) -> (x["Clean2__volume"] <= y["Clean2__post-transfer"]),
        "Clean1__transferred" => (x,y) -> (x["Clean1__volume"] <= y["Clean1__post-transfer"]),
        "G5__transferred" => (x,y) -> (x["G5__volume"] <= y["G5__post-transfer"]),
        "G4__transferred" => (x,y) -> (x["G4__volume"] <= y["G4__post-transfer"]),
        "G3__transferred" => (x,y) -> (x["G3__volume"] <= y["G3__post-transfer"]),
        "G2__transferred" => (x,y) -> (x["G2__volume"] <= y["G2__post-transfer"]),
        "G1__transferred" => (x,y) -> (x["G1__volume"] <= y["G1__post-transfer"]),
        "G0__transferred" => (x,y) -> (x["G0__volume"] <= y["G0__post-transfer"])
    )

    dilute = Dict(
        "G0" => (x,y) -> (x["G0__diluted"] < y["G0__post-dilution"]),
        "G1" => (x,y) -> (x["G1__diluted"] < y["G1__post-dilution"] && x["G0__transferred"]),
        "G2" => (x,y) -> (x["G2__diluted"] < y["G2__post-dilution"] && x["G1__transferred"]),
        "G3" => (x,y) -> (x["G3__diluted"] < y["G3__post-dilution"] && x["G2__transferred"]),
        "G4" => (x,y) -> (x["G4__diluted"] < y["G4__post-dilution"] && x["G3__transferred"]),
        "G5" => (x,y) -> (x["G5__diluted"] < y["G5__post-dilution"] && x["G4__transferred"]),
        "Clean1" => (x,y) -> (x["Clean1__diluted"] < y["Clean1__post-dilution"] && x["G5__transferred"]),
        "Clean2" => (x,y) -> (x["Clean2__diluted"] < y["Clean2__post-dilution"] && x["Clean1__transferred"]),
        "Clean3" => (x,y) -> (x["Clean3__diluted"] < y["Clean3__post-dilution"] && x["Clean2__transferred"]),
        "Clean4" => (x,y) -> (x["Clean4__diluted"] < y["Clean4__post-dilution"] && x["Clean3__transferred"]),
        "Clean5" => (x,y) -> (x["Clean5__diluted"] < y["Clean5__post-dilution"] && x["Clean4__transferred"]),
        "Outdoor1" => (x,y) -> (x["Outdoor1__diluted"] < y["Outdoor1__post-dilution"] && x["Clean5__transferred"]),
        "Outdoor2" => (x,y) -> (x["Outdoor2__diluted"] < y["Outdoor2__post-dilution"] && x["Outdoor1__transferred"]),
        "Outdoor3" => (x,y) -> (x["Outdoor3__diluted"] < y["Outdoor3__post-dilution"] && x["Outdoor2__transferred"]),
        "Outdoor4_1" => (x,y) -> (x["Outdoor4_1__diluted"] < y["Outdoor4_1__post-dilution"] && x["Outdoor3__transferred"]),
        "Outdoor4_2" => (x,y) -> (x["Outdoor4_2__diluted"] < y["Outdoor4_2__post-dilution"] && x["Outdoor3__transferred"]),
        # Addressing the two possible scenarios with the or operator (||)
        "Outdoor5_1" => (x,y) -> (x["day"] == 1 &&
                                  x["Outdoor5_1__diluted"] < y["Outdoor5_1__post-dilution"] && x["Outdoor4_1__transferred"] ||
                                  x["day"] == 2 &&
                                  x["Outdoor5_1__diluted"] < y["Outdoor5_1__post-dilution"] && x["Cluster1__filled"] && x["Cluster1__equalised"]),
        "Outdoor5_2" => (x,y) -> (x["day"] == 1 &&
                                  x["Outdoor5_2__diluted"] < y["Outdoor5_2__post-dilution"] && x["Outdoor4_1__transferred"] ||
                                  x["day"] == 2 &&
                                  x["Outdoor5_2__diluted"] < y["Outdoor5_2__post-dilution"] && x["Cluster1__filled"] && x["Cluster1__equalised"]),
        "Outdoor5_3" => (x,y) -> (x["day"] == 1 &&
                                  x["Outdoor4_1__transferred"] && x["Outdoor4_2__transferred"] && x["Outdoor5_3__diluted"] < y["Outdoor5_3__post-dilution"] ||
                                  x["day"] == 2 &&
                                  x["Cluster2__equalised"] && x["Outdoor5_3__diluted"] < y["Outdoor5_3__post-dilution"]),
        "Outdoor5_4" => (x,y) -> (x["day"] == 1 &&
                                  x["Outdoor4_1__transferred"] && x["Outdoor4_2__transferred"] && x["Outdoor5_4__diluted"] < y["Outdoor5_4__post-dilution"] ||
                                  x["day"] == 2 &&
                                  x["Cluster2__equalised"] && x["Outdoor5_4__diluted"] < y["Outdoor5_4__post-dilution"]),
        "Outdoor5_5" => (x,y) -> (x["day"] == 1 &&
                                  x["Outdoor4_1__transferred"] && x["Outdoor4_2__transferred"] && x["Outdoor5_5__diluted"] < y["Outdoor5_5__post-dilution"] ||
                                  x["day"] == 2 &&
                                  x["Outdoor5_5__diluted"] < y["Outdoor5_5__post-dilution"]),
        "Outdoor5_6" => (x,y) -> (x["day"] == 1 &&
                                  x["Outdoor4_1__transferred"] && x["Outdoor4_2__transferred"] && x["Outdoor5_6__diluted"] < y["Outdoor5_6__post-dilution"] ||
                                  x["day"] == 2 &&
                                  x["Outdoor5_6__diluted"] < y["Outdoor5_6__post-dilution"])
    )

    sidetransfer = Dict(
        # Day 1
        # I cannot fill CL3 with the volume of OD4_2, I have to transfer some volume from OD4_1 before filling it with the full OD4_2 volume
        #                                                               After equalisation        _________Everything that OD4_1 can transfer___________                             
        #                                                                        |               |                                                       |
        "Cluster3__filled" => (x,y) -> (x["Outdoor5_5__volume"] >= abs(x["Cluster3__setpoint"] - (y["Outdoor4_1__capacity"] - y["Outdoor4_1__post-transfer"]))),
        # Day 2
        "Cluster1__filled" => (x,y) -> (x["Outdoor5_1__transferred"] && (x["Outdoor5_1__volume"] + x["Outdoor5_2__volume"]) >= x["Cluster1__setpoint"]),
        # General
        "Cluster1__equalised" => (x) -> (x["Cluster1__filled"] && x["Outdoor4_1__transferred"] && abs(x["Outdoor5_1__volume"] - x["Outdoor5_2__volume"]) < 0.022),
        "Cluster2__equalised" => (x) -> (x["day"] == 1 &&
                                         x["Cluster3__filled"] && abs(x["Outdoor5_3__volume"] - x["Outdoor5_4__volume"]) < 0.022 ||
                                         x["day"] == 2 &&
                                         x["Cluster1__filled"] && abs(x["Outdoor5_3__volume"] - x["Outdoor5_4__volume"]) < 0.022),
        "Cluster3__equalised" => (x) -> (x["day"] == 1 &&
                                         x["Cluster3__filled"] && abs(x["Outdoor5_5__volume"] - x["Outdoor5_6__volume"]) < 0.022)
    )

    gate = Dict(
        "G0__G1" => (x,y) -> (x["G0__volume"] > y["G0__post-transfer"] && !x["G0__transferred"]&& x["G1__transferred"]),
        "G1__G2" => (x,y) -> (x["G1__volume"] > y["G1__post-transfer"] && !x["G1__transferred"]&& x["G2__transferred"]),
        "G2__G3" => (x,y) -> (x["G2__volume"] > y["G2__post-transfer"] && !x["G2__transferred"]&& x["G3__transferred"]),
        "G3__G4" => (x,y) -> (x["G3__volume"] > y["G3__post-transfer"] && !x["G3__transferred"]&& x["G4__transferred"]),
        "G4__G5" => (x,y) -> (x["G4__volume"] > y["G4__post-transfer"] && !x["G4__transferred"]&& x["G5__transferred"]),
        "G5__Clean1" => (x,y) -> (x["G5__volume"] > y["G5__post-transfer"] && !x["G5__transferred"]&& x["Clean1__transferred"]),
        "Clean1__Clean2" => (x,y) -> (x["Clean1__volume"] > y["Clean1__post-transfer"] && !x["Clean1__transferred"] && x["Clean2__transferred"]),
        "Clean2__Clean3" => (x,y) -> (x["Clean2__volume"] > y["Clean2__post-transfer"] && !x["Clean2__transferred"] && x["Clean3__transferred"]),
        "Clean3__Clean4" => (x,y) -> (x["Clean3__volume"] > y["Clean3__post-transfer"] && !x["Clean3__transferred"] && x["Clean4__transferred"]),
        "Clean4__Clean5" => (x,y) -> (x["Clean4__volume"] > y["Clean4__post-transfer"] && !x["Clean4__transferred"] && x["Clean5__transferred"]),
        "Clean5__Outdoor1" => (x,y) -> (x["Clean5__volume"] > y["Clean5__post-transfer"] && !x["Clean5__transferred"] && x["Outdoor1__transferred"]),
        "Outdoor1__Outdoor2" => (x,y) -> (x["Outdoor1__volume"] > y["Outdoor1__post-transfer"] && !x["Outdoor1__transferred"] && x["Outdoor2__transferred"]),
        "Outdoor2__Outdoor3" => (x,y) -> (x["Outdoor2__volume"] > y["Outdoor2__post-transfer"] && !x["Outdoor2__transferred"] && x["Outdoor3__transferred"]),
        # Day dependent
        "Outdoor3__Outdoor4_1" => (x,y) -> (x["day"] == 1 &&
                                            x["Outdoor3__volume"] > y["Outdoor3__post-transfer"] && !x["Outdoor3__transferred"] &&
                                            x["Outdoor4_1__transferred"] && x["Outdoor4_2__transferred"] ||
                                            x["day"] == 2 &&
                                            x["Outdoor3__volume"] > y["Outdoor3__post-transfer"] && !x["Outdoor3__transferred"] &&
                                            x["Outdoor4_1__transferred"] && x["Outdoor4_2__transferred"] && x["Outdoor5_1__transferred"] && x["Outdoor5_2__transferred"]),
        "Outdoor3__Outdoor4_2" => (x,y) -> (x["day"] == 1 &&
                                            x["Outdoor3__volume"] > y["Outdoor3__post-transfer"] && !x["Outdoor3__transferred"] &&
                                            x["Outdoor4_2__transferred"] && x["Outdoor4_1__transferred"] ||
                                            x["day"] == 2 &&
                                            x["Outdoor3__volume"] > y["Outdoor3__post-transfer"] && !x["Outdoor3__transferred"] &&
                                            x["Outdoor4_1__transferred"] && x["Outdoor4_2__transferred"] && x["Outdoor5_1__transferred"] && x["Outdoor5_2__transferred"]),
        "Outdoor4_1__Outdoor5_2" => (x,y) -> (false),
        "Outdoor4_1__Outdoor5_3" => (x,y) -> (x["day"] == 1 &&
                                              x["Outdoor4_1__volume"] > y["Outdoor4_1__post-transfer"] && !x["Outdoor4_1__transferred"] ||
                                              x["day"] == 2 && (false)),
        "Outdoor4_2__Outdoor5_4" => (x,y) -> (false),
        "Outdoor4_2__Outdoor5_5" => (x,y) -> (x["day"] == 1 &&
                                              x["Outdoor4_2__volume"] > y["Outdoor4_2__post-transfer"] && !x["Outdoor4_2__transferred"] && x["Cluster3__filled"] ||
                                              x["day"] == 2 && (false)),
        "Outdoor5_1__harvester" => (x,y) -> (x["day"] == 1 &&
                                             x["Outdoor5_1__volume"] > y["Outdoor5_1__post-transfer"] && !x["Outdoor5_1__transferred"] ||
                                             x["day"] == 2 && (false)),
        "Outdoor5_2__harvester" => (x,y) -> (x["day"] == 1 &&
                                             x["Outdoor5_2__volume"] > y["Outdoor5_2__post-transfer"] && !x["Outdoor5_2__transferred"] ||
                                             x["day"] == 2 && (false)),
        "Outdoor5_3__harvester" => (x,y) -> (x["day"] == 1 &&
                                             x["Outdoor5_3__volume"] > y["Outdoor5_3__post-transfer"] && !x["Outdoor5_3__transferred"] ||
                                             x["day"] == 2 && (false)),
        "Outdoor5_4__harvester" => (x,y) -> (x["day"] == 1 &&
                                             x["Outdoor5_4__volume"] > y["Outdoor5_4__post-transfer"] && !x["Outdoor5_4__transferred"] ||
                                             x["day"] == 2 && (false)),
        "Outdoor5_5__harvester" => (x,y) -> (x["day"] == 1 &&
                                             x["Outdoor5_5__volume"] > y["Outdoor5_5__post-transfer"] && !x["Outdoor5_5__transferred"] ||
                                             x["day"] == 2 && (false)),
        "Outdoor5_6__harvester" => (x,y) -> (x["day"] == 1 &&
                                             x["Outdoor5_6__volume"] > y["Outdoor5_6__post-transfer"] && !x["Outdoor5_6__transferred"] ||
                                             x["day"] == 2 && (false)),
        # Side transfers
        "Outdoor5_1__Outdoor5_2" => (x,y) -> (x["day"] == 1 && (false) ||
                                              x["day"] == 2 &&
                                              x["Outdoor5_1__transferred"] && x["Outdoor5_2__transferred"] && !x["Cluster1__equalised"]),
        "Outdoor5_2__Outdoor5_3" => (x,y) -> (x["day"] == 1 && (false) ||
                                              x["day"] == 2 &&
                                              x["Outdoor5_1__transferred"] && x["Outdoor5_2__transferred"] && !x["Cluster1__filled"]),
        "Outdoor5_3__Outdoor5_4" => (x,y) -> (!x["Cluster2__equalised"]),
        "Outdoor5_4__Outdoor5_5" => (x,y) -> (x["day"] == 1 &&
                                              !x["Cluster3__filled"] ||
                                              x["day"] == 2 && (false)),
        "Outdoor5_6__Outdoor5_5" => (x,y) -> (x["day"] == 1 &&
                                              !x["Cluster3__equalised"] ||
                                              x["day"] == 2 && (false))
    )

    bleed = Dict(
        "Outdoor5_1__harvester" => (x,y) -> (x["day"] == 1 &&
                                             x["Outdoor5_1__volume"] > y["Outdoor5_1__post-transfer"] && !x["Outdoor5_1__transferred"] ||
                                             x["day"] == 2 && (false)),
        "Outdoor5_2__harvester" => (x,y) -> (x["day"] == 1 &&
                                             x["Outdoor5_2__volume"] > y["Outdoor5_2__post-transfer"] && !x["Outdoor5_2__transferred"] ||
                                             x["day"] == 2 && (false)),
        "Outdoor5_3__harvester" => (x,y) -> (false),
        "Outdoor5_4__harvester" => (x,y) -> (false),
        "Outdoor5_5__harvester" => (x,y) -> (false),
        "Outdoor5_6__harvester" => (x,y) -> (false),
        "Outdoor5_1__Outdoor5_2" => (x,y) -> (false),
        "Outdoor5_2__Outdoor5_3" => (x,y) -> (false),
        "Outdoor5_3__Outdoor5_4" => (x,y) -> (false),
        "Outdoor5_4__Outdoor5_5" => (x,y) -> (false),
        "Outdoor5_6__Outdoor5_5" => (x,y) -> (false),
        "Outdoor4_2__Outdoor5_4" => (x,y) -> (false),
        "Outdoor4_2__Outdoor5_5" => (x,y) -> (false),
        "Outdoor4_1__Outdoor5_2" => (x,y) -> (false),
        "Outdoor4_1__Outdoor5_3" => (x,y) -> (false),
        "Outdoor3__Outdoor4_2"  => (x, y) -> (x["Outdoor3__volume"] > y["Outdoor3__post-transfer"] && !x["Outdoor3__transferred"]),
        "Outdoor3__Outdoor4_1"  => (x, y) -> (x["Outdoor3__volume"] > y["Outdoor3__post-transfer"] && !x["Outdoor3__transferred"]),
        "Outdoor2__Outdoor3"  => (x, y) -> (x["Outdoor2__volume"] > y["Outdoor2__post-transfer"] && !x["Outdoor2__transferred"]),
        "Outdoor1__Outdoor2"  => (x, y) -> (x["Outdoor1__volume"] > y["Outdoor1__post-transfer"] && !x["Outdoor1__transferred"]),
        "Clean5__Outdoor1" => (x, y) -> (x["Clean5__volume"] > y["Clean5__post-transfer"] && !x["Clean5__transferred"]),
        "Clean4__Clean5" => (x,y) -> (x["Clean4__volume"] > y["Clean4__post-transfer"] && !x["Clean4__transferred"]),
        "Clean3__Clean4" => (x,y) -> (x["Clean3__volume"] > y["Clean3__post-transfer"] && !x["Clean3__transferred"]),
        "Clean2__Clean3" => (x, y) -> (x["Clean2__volume"] > y["Clean2__post-transfer"] && !x["Clean2__transferred"]),
        "Clean1__Clean2" => (x, y) -> (x["Clean1__volume"] > y["Clean1__post-transfer"] && !x["Clean1__transferred"]),
        "G5__Clean1" => (x,y) -> (x["G5__volume"] > y["G5__post-transfer"] && !x["G5__transferred"]),
        "G4__G5" => (x, y) -> (x["G4__volume"] > y["G4__post-transfer"] && !x["G4__transferred"]),
        "G3__G4" => (x, y) -> (x["G3__volume"] > y["G3__post-transfer"] && !x["G3__transferred"]),
        "G2__G3" => (x, y) -> (x["G2__volume"] > y["G2__post-transfer"] && !x["G2__transferred"]),
        "G1__G2" => (x, y) -> (x["G1__volume"] > y["G1__post-transfer"] && !x["G1__transferred"]),
        "G0__G1" => (x, y) -> (x["G0__volume"] > y["G0__post-transfer"] && !x["G0__transferred"])
    )

    dilution_post_bleeding = Dict(
        "G0" => (x,y) -> (x["G0__diluted"] < y["G0__post-dilution"]),
        "G1" => (x,y) -> (x["G1__diluted"] < y["G1__post-dilution"] && x["G1__transferred"]),
        "G2" => (x,y) -> (x["G2__diluted"] < y["G2__post-dilution"] && x["G2__transferred"]),
        "G3" => (x,y) -> (x["G3__diluted"] < y["G3__post-dilution"] && x["G3__transferred"]),
        "G4" => (x,y) -> (x["G4__diluted"] < y["G4__post-dilution"] && x["G4__transferred"]),
        "G5" => (x,y) -> (x["G5__diluted"] < y["G5__post-dilution"] && x["G5__transferred"]),
        "Clean1" => (x,y) -> (x["Clean1__diluted"] < y["Clean1__post-dilution"] && x["Clean1__transferred"]),
        "Clean2" => (x,y) -> (x["Clean2__diluted"] < y["Clean2__post-dilution"] && x["Clean2__transferred"]),
        "Clean3" => (x,y) -> (x["Clean3__diluted"] < y["Clean3__post-dilution"] && x["Clean3__transferred"]),
        "Clean4" => (x,y) -> (x["Clean4__diluted"] < y["Clean4__post-dilution"] && x["Clean4__transferred"]),
        "Clean5" => (x,y) -> (x["Clean5__diluted"] < y["Clean5__post-dilution"] && x["Clean5__transferred"]),
        "Outdoor1" => (x,y) -> (x["Outdoor1__diluted"] < y["Outdoor1__post-dilution"] && x["Outdoor1__transferred"]),
        "Outdoor2" => (x,y) -> (x["Outdoor2__diluted"] < y["Outdoor2__post-dilution"] && x["Outdoor2__transferred"]),
        "Outdoor3" => (x,y) -> (x["Outdoor3__diluted"] < y["Outdoor3__post-dilution"] && x["Outdoor3__transferred"]),
        "Outdoor4_1" => (x,y) -> (x["Outdoor4_1__diluted"] < y["Outdoor4_1__post-dilution"] && x["Outdoor3__transferred"]),
        "Outdoor4_2" => (x,y) -> (x["Outdoor4_2__diluted"] < y["Outdoor4_2__post-dilution"] && x["Outdoor3__transferred"]),
        "Outdoor5_1" => (x,y) -> (false),
        "Outdoor5_2" => (x,y) -> (false),
        "Outdoor5_3" => (x,y) -> (false),
        "Outdoor5_4" => (x,y) -> (false),
        "Outdoor5_5" => (x,y) -> (false),
        "Outdoor5_6" => (x,y) -> (false)
    )
end
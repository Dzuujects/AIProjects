(define (problem lunar-mission-3)
    (:domain lunar-extended)

    (:objects
        rover1 rover2 - rover
        lander1 lander2 - lander
        waypoint1 waypoint2 waypoint3 waypoint4 waypoint5 waypoint6 - waypoint
        image1 image2 - image
        scan1 scan2 - scan
        sample1 sample2 - sample
        Alice Bob - astronaut
        CR1 CR2 - controlRoom
        DB1 DB2 - dockingBay
    )

    (:init
        ; Lander 1 initiation
        (landed lander1)
        (not(attached rover1 lander1))
        (lAt lander1 waypoint2)
        (rAt rover1 waypoint2)
        (rBelongsTo rover1 lander1)
        (noSample lander1)

        ; Lander 2 initiation
        (not(landed lander2))
        (attached rover2 lander2)
        (rBelongsTo rover2 lander2)
        (noSample lander2)

        ; Rover empty states
        (not(sampleCollected rover1))
        (not(dataCollected rover1))
        (not(sampleCollected rover2))
        (not(dataCollected rover2))

        ; Astronaut asociated landers
        (aBelongsTo Alice lander1)
        (aBelongsTo Bob lander2)

        ; Astronaut initial positions
        (aAtDB Alice DB1)
        (aAtCR Bob CR2)

        ; Lander room associations
        (oBelongsTo CR1 DB1 lander1)
        (oBelongsTo CR2 DB2 lander2)

        ; Initiate waypoint connections
        (connected waypoint1 waypoint2)
        (connected waypoint2 waypoint1)
        (connected waypoint2 waypoint3)
        (connected waypoint2 waypoint4)
        (connected waypoint3 waypoint5)
        (connected waypoint4 waypoint2)
        (connected waypoint5 waypoint3)
        (connected waypoint5 waypoint6)
        (connected waypoint6 waypoint4)

        ; Object allocations
        (imageAt image1 waypoint3)
        (scanAt scan1 waypoint4)
        (imageAt image2 waypoint2)
        (scanAt scan2 waypoint6)
        (sampleAt sample1 waypoint5)
        (sampleAt sample2 waypoint1)
    )

    (:goal
        (and
            (imageStored image1)
            (scanStored scan1)
            (imageStored image2)
            (scanStored scan2)
            (sampleStored sample1)
            (sampleStored sample2)
        )
    )
)
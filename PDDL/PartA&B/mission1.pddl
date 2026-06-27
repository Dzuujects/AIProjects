(define (problem lunar-mission-1)
    (:domain lunar)

    (:objects
        rover1 - rover
        lander1 - lander
        waypoint1 waypoint2 waypoint3 waypoint4 waypoint5 - waypoint
        image1 - image
        scan1 - scan
        sample1 - sample
    )

    (:init
        ; rover and lander initial locations and states
        (attached rover1 lander1)
        (belongsTo rover1 lander1)
        (noSample lander1)
        (not(landed lander1))
        (not(sampleCollected rover1))
        (not(dataCollected rover1))

        ; waypoint connections
        (connected waypoint1 waypoint2)
        (connected waypoint1 waypoint4)
        (connected waypoint2 waypoint3)
        (connected waypoint3 waypoint5)
        (connected waypoint4 waypoint3)
        (connected waypoint5 waypoint1)

        ; object allocations
        (imageAt image1 waypoint5)
        (scanAt scan1 waypoint3)
        (sampleAt sample1 waypoint1)
    )

    (:goal
        (and
            (imageStored image1)
            (scanStored scan1)
            (sampleStored sample1)
        )
    )
)

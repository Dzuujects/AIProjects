(define (problem lunar-mission-2)
    (:domain lunar)

    (:objects
        rover1 rover2 - rover
        lander1 lander2 - lander
        waypoint1 waypoint2 waypoint3 waypoint4 waypoint5 waypoint6 - waypoint
        image1 image2 - image
        scan1 scan2 - scan
        sample1 sample2 - sample
    )

    (:init
        ; lander1 and rover1 initial location and states
        (landed lander1)
        (not(attached rover1 lander1))
        (lAt lander1 waypoint2)
        (rAt rover1 waypoint2)
        (belongsTo rover1 lander1)
        (noSample lander1)
        
        ; lander2 and rover2 initial location and states
        (not(landed lander2))
        (attached rover2 lander2)
        (belongsTo rover2 lander2)
        (noSample lander2)

        ; rover empty states
        (not(sampleCollected rover1))
        (not(dataCollected rover1))
        (not(sampleCollected rover2))
        (not(dataCollected rover2))

        ; waypoint connections
        (connected waypoint1 waypoint2)
        (connected waypoint2 waypoint1)
        (connected waypoint2 waypoint3)
        (connected waypoint2 waypoint4)
        (connected waypoint3 waypoint5)
        (connected waypoint4 waypoint2)
        (connected waypoint5 waypoint3)
        (connected waypoint5 waypoint6)
        (connected waypoint6 waypoint4)

        ; object allocations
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
(define (domain lunar-extended)
    (:requirements :strips :typing :negative-preconditions)

    ; -------------------------------
    ; Types
    ; -------------------------------

    ; EXAMPLE

    ; (:types
    ;     parent_type
    ;     child_type - parent_type

    ; )
    (:types
        rover
        lander
        waypoint
        image
        scan
        sample
        astronaut
        controlRoom
        dockingBay
    )

    ; -------------------------------
    ; Predicates
    ; -------------------------------

    ; EXAMPLE

    ; (:predicates
    ;     (no_arity_predicate)
    ;     (one_arity_predicate ?p - parameter_type)
    ; )

    (:predicates
        (rAt ?r - rover ?w - waypoint)
        (lAt ?l - lander ?w - waypoint)
        (aAtCR ?a - astronaut ?c - controlRoom)
        (aAtDB ?a - astronaut ?d - DockingBay)
        (landed ?l - lander)
        (sampleCollected ?r - rover)
        (sampleStored ?p - sample)
        (noSample ?l - lander)
        (dataCollected ?r - rover)
        (imageStored ?g - image)
        (scanStored ?s - scan)
        (attached ?r - rover ?l - lander)
        (connected ?w1 - waypoint ?w2 - waypoint)
        (rBelongsTo ?r - rover ?l - lander)
        (aBelongsTo ?a - astronaut ?l - lander)
        (oBelongsTo ?c - controlRoom ?d - dockingBay ?l - lander)
        (imageAt ?g - image ?w - waypoint)
        (scanAt ?s - scan ?w - waypoint)
        (sampleAt ?p - sample ?w - waypoint)
        (hasImage ?g - image ?r - rover)
        (hasScan ?s - scan ?r - rover)
        (hasSample ?p - sample ?r - rover)
    )

    ; -------------------------------
    ; Actions
    ; -------------------------------

    ; EXAMPLE

    ; (:action action-template
    ;     :parameters (?p - parameter_type)
    ;     :precondition (and
    ;         (one_arity_predicate ?p)
    ;     )
    ;     :effect
    ;     (and
    ;         (no_arity_predicate)
    ;         (not (one_arity_predicate ?p))
    ;     )
    ; )

    ; makes the lander land
    (:action land
        :parameters (?r - rover ?l - lander ?w - waypoint)
        :precondition (and
            (not (landed ?l ))
            (attached ?r ?l)
        )
        :effect (and
            (lAt ?l  ?w )
            (landed ?l )
        )
    )

    ; deploys the rover from the lander at the lander waypoint
    (:action deploy
        :parameters (?r - rover ?l - lander ?w - waypoint ?d - dockingBay ?a - astronaut ?c - controlRoom)
        :precondition (and
            (rBelongsTo ?r ?l)
            (aBelongsTo ?a ?l)
            (oBelongsTo ?c ?d ?l)
            (landed ?l)
            (attached ?r ?l)
            (aAtDB ?a ?d)
            (lAt ?l ?w)
        )
        :effect (and
            (rAt ?r ?w)
            (not(attached ?r ?l))
        )
    )

    ; moves rover from one waypoint to another connected waypoint
    (:action moveRover
        :parameters (?r - rover ?w1 - waypoint ?w2 - waypoint)
        :precondition (and
            (rAt ?r ?w1)
            (connected ?w1 ?w2)
        )
        :effect (and
            (not (rAt ?r ?w1))
            (rAt ?r ?w2)
        )
    )

    ; moves astronaut from control room to docking bay
    (:action moveAstronautToDockingBay
        :parameters (?a - astronaut ?c - controlRoom ?d - dockingBay ?l - lander)
        :precondition (and
            (aAtCR ?a ?c)
            (not(aAtDB ?a ?d))
            (oBelongsTo ?c ?d ?l)
        )
        :effect (and
            (not (aAtCR ?a ?c))
            (aAtDB ?a ?d)
        )
    )

    ; moves astronaut from docking bay to control room
    (:action moveAstronautToControlRoom
        :parameters (?a - astronaut ?c - controlRoom ?d - dockingBay ?l - lander)
        :precondition (and
            (aAtDB ?a ?d)
            (not(aAtCR ?a ?c))
            (oBelongsTo ?c ?d ?l)
        )
        :effect (and
            (not (aAtDB ?a ?d))
            (aAtCR ?a ?c)
        )
    )

    ; rover takes an image at its current location
    (:action takeImageRover
        :parameters (?r - rover ?w - waypoint ?g - image)
        :precondition (and
            (not(dataCollected ?r))
            (rAt ?r ?w)
            (imageAt ?g ?w)
        )
        :effect (and
            (dataCollected ?r)
            (not(imageAt ?g ?w))
            (hasImage ?g ?r)
        )
    )

    ; rover takes a scan at its current location
    (:action collectScanRover
        :parameters (?r - rover ?w - waypoint ?s - scan)
        :precondition (and
            (not(dataCollected ?r))
            (rAt ?r ?w)
            (scanAt ?s ?w)
        )
        :effect (and
            (dataCollected ?r)
            (not(scanAt ?s ?w))
            (hasScan ?s ?r)
        )
    )

    ; rover collects a sample at its current location
    (:action collectSampleRover
        :parameters (?r - rover ?w - waypoint ?p - sample)
        :precondition (and
            (not(sampleCollected ?r))
            (rAt ?r ?w)
            (sampleAt ?p ?w)
        )
        :effect (and
            (sampleCollected ?r)
            (not(sampleAt ?p ?w))
            (hasSample ?p ?r)
        )
    )

    ; rover transfers an image to the lander it belongs to
    (:action transferImageRoverToLander
        :parameters (?r - rover ?l - lander ?g - image ?a - astronaut ?c - controlRoom)
        :precondition (and
            (rBelongsTo ?r ?l)
            (dataCollected ?r)
            (aBelongsTo ?a ?l)
            (aAtCR ?a ?c)
            (hasImage ?g ?r)
        )
        :effect (and
            (imageStored ?g)
            (not(dataCollected ?r))
            (not(hasImage ?g ?r))

        )
    )

    ; rover transfers a scan to the lander it belongs to
    (:action transferScanRoverToLander
        :parameters (?r - rover ?l - lander ?s - scan ?a - astronaut ?c - controlRoom)
        :precondition (and
            (rBelongsTo ?r ?l)
            (dataCollected ?r)
            (aBelongsTo ?a ?l)
            (aAtCR ?a ?c)
            (hasScan ?s ?r)
        )
        :effect (and
            (scanStored ?s)
            (not(dataCollected ?r))
            (not(hasScan ?s ?r))

        )
    )

    ; rover transfers a sample to the lander it belongs to
    ; rover must be at the same waypoint as the lander
    (:action transferSampleRoverToLander
        :parameters (?r - rover ?l - lander ?w - waypoint ?p - sample ?a - astronaut ?d - DockingBay)
        :precondition (and
            (rBelongsTo ?r ?l)
            (rAt ?r ?w)
            (lAt ?l ?w)
            (noSample ?l)
            (aBelongsTo ?a ?l)
            (aAtDB ?a ?d)
            (sampleCollected ?r)
            (hasSample ?p ?r)
        )
        :effect (and
            (sampleStored ?p)
            (not(noSample ?l))
            (not(sampleCollected ?r))
            (not(hasSample ?p ?r))

        )
    )
)
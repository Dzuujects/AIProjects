(define (domain lunar)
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
        (rAt ?r - rover ?w - waypoint) ; rover position
        (lAt ?l - lander ?w - waypoint) ; lander position
        (landed ?l - lander)
        (sampleCollected ?r - rover)
        (sampleStored ?p - sample)
        (noSample ?l - lander)
        (dataCollected ?r - rover)
        (imageStored ?g - image)
        (scanStored ?s - scan)
        (attached ?r - rover ?l - lander)
        (connected ?w1 - waypoint ?w2 - waypoint)
        (belongsTo ?r - rover ?l - lander)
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
        :parameters (?r - rover ?l - lander ?w - waypoint)
        :precondition (and
            (belongsTo ?r ?l)
            (landed ?l)
            (attached ?r ?l)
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
        :parameters (?r - rover ?l - lander ?g - image)
        :precondition (and
            (belongsTo ?r ?l)
            (dataCollected ?r)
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
        :parameters (?r - rover ?l - lander ?s - scan)
        :precondition (and
            (belongsTo ?r ?l)
            (dataCollected ?r)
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
        :parameters (?r - rover ?l - lander ?w - waypoint ?p - sample)
        :precondition (and
            (belongsTo ?r ?l)
            (rAt ?r ?w)
            (lAt ?l ?w)
            (noSample ?l)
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
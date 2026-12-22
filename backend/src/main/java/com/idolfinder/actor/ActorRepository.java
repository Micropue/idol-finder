package com.idolfinder.actor;

import java.util.Optional;

public interface ActorRepository {
    Optional<ActorDetail> findActorDetail(long id);
}

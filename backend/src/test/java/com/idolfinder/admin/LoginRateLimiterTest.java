package com.idolfinder.admin;

import org.junit.jupiter.api.Test;

import java.time.Duration;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class LoginRateLimiterTest {
    @Test
    void limitsEachClientAndTheGlobalWindowThenResetsAfterExpiry() {
        LoginRateLimiter limiter = new LoginRateLimiter(2, 3, Duration.ofMinutes(10));
        long start = 1_000L;

        assertThat(limiter.tryAcquire("10.0.0.1", start)).isTrue();
        assertThat(limiter.tryAcquire("10.0.0.1", start + 1)).isTrue();
        assertThat(limiter.tryAcquire("10.0.0.1", start + 2)).isFalse();
        assertThat(limiter.tryAcquire("10.0.0.2", start + 3)).isTrue();
        assertThat(limiter.tryAcquire("10.0.0.3", start + 4)).isFalse();
        assertThat(limiter.tryAcquire("10.0.0.1", start + Duration.ofMinutes(10).toMillis()))
                .isTrue();
    }

    @Test
    void validatesConfiguration() {
        assertThatThrownBy(() -> new LoginRateLimiter(0, 10, Duration.ofMinutes(10)))
                .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new LoginRateLimiter(10, 0, Duration.ofMinutes(10)))
                .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new LoginRateLimiter(10, 10, Duration.ZERO))
                .isInstanceOf(IllegalArgumentException.class);
    }
}

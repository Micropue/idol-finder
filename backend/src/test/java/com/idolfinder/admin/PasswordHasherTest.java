package com.idolfinder.admin;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class PasswordHasherTest {
    private static final String ASCII_VECTOR =
            "pbkdf2-sha256$1000$MDEyMzQ1Njc4OWFiY2RlZg"
                    + "$HqQNaa77mqLwBs4pyOmwC15Tn/D2e8M7k4Jpbww65t4";
    private static final String UNICODE_VECTOR =
            "pbkdf2-sha256$1000$ZmVkY2JhOTg3NjU0MzIxMA"
                    + "$jQ1dEgGhc7jlRDolT+Dk1IaZIZMnNCbr/ZBT1Anjngc";

    @Test
    void verifiesKnownPbkdf2VectorsIncludingUtf8Passwords() {
        PasswordHasher hasher = new PasswordHasher(1_000);

        assertThat(hasher.verify("correct-password", ASCII_VECTOR)).isTrue();
        assertThat(hasher.verify("密码🔐test", UNICODE_VECTOR)).isTrue();
        assertThat(hasher.verify("wrong-password", ASCII_VECTOR)).isFalse();
    }

    @Test
    void hashesWithFreshSaltAndRejectsInvalidInputs() {
        PasswordHasher hasher = new PasswordHasher(1_000);

        String first = hasher.hash("correct-password");
        String second = hasher.hash("correct-password");

        assertThat(first).isNotEqualTo(second);
        assertThat(hasher.verify("correct-password", first)).isTrue();
        assertThat(hasher.verify("correct-password", second)).isTrue();
        assertThat(hasher.verify("correct-password", "malformed")).isFalse();
        assertThat(hasher.verify("correct-password", "pbkdf2-sha256$1$abcd$abcd")).isFalse();
        assertThat(hasher.verify("", first)).isFalse();
        assertThat(hasher.verify("x".repeat(257), first)).isFalse();
        assertThatThrownBy(() -> hasher.hash("")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> hasher.hash("x".repeat(257)))
                .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new PasswordHasher(999))
                .isInstanceOf(IllegalArgumentException.class);
    }
}

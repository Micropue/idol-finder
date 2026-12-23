package com.idolfinder.admin;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Arrays;
import java.util.Base64;

public final class PasswordHasher {
    private static final String ALGORITHM = "pbkdf2-sha256";
    private static final int DEFAULT_ITERATIONS = 600_000;
    private static final int MIN_ITERATIONS = 1_000;
    private static final int MAX_ITERATIONS = 2_000_000;
    private static final int SALT_BYTES = 16;
    private static final int HASH_BYTES = 32;
    private static final int MAX_PASSWORD_LENGTH = 256;
    private static final String HMAC_ALGORITHM = "HmacSHA256";

    private final SecureRandom secureRandom = new SecureRandom();
    private final int iterations;

    public PasswordHasher() {
        this(DEFAULT_ITERATIONS);
    }

    public PasswordHasher(int iterations) {
        if (iterations < MIN_ITERATIONS || iterations > MAX_ITERATIONS) {
            throw new IllegalArgumentException("PBKDF2 迭代次数超出允许范围");
        }
        this.iterations = iterations;
    }

    public String hash(String password) {
        if (!isAcceptablePassword(password)) {
            throw new IllegalArgumentException("密码格式无效");
        }
        byte[] salt = new byte[SALT_BYTES];
        secureRandom.nextBytes(salt);
        byte[] derived = derive(password, salt, iterations, HASH_BYTES);
        return ALGORITHM
                + "$" + iterations
                + "$" + encode(salt)
                + "$" + encode(derived);
    }

    public boolean verify(String password, String encodedHash) {
        if (!isAcceptablePassword(password) || encodedHash == null) {
            return false;
        }

        String[] parts = encodedHash.split("\\$", -1);
        if (parts.length != 4 || !ALGORITHM.equals(parts[0])) {
            return false;
        }

        int parsedIterations;
        byte[] salt;
        byte[] expected;
        try {
            parsedIterations = Integer.parseInt(parts[1]);
            if (parsedIterations < MIN_ITERATIONS || parsedIterations > MAX_ITERATIONS) {
                return false;
            }
            salt = decode(parts[2]);
            expected = decode(parts[3]);
        } catch (IllegalArgumentException exception) {
            return false;
        }

        if (salt.length < SALT_BYTES || salt.length > 64 || expected.length != HASH_BYTES) {
            return false;
        }

        try {
            byte[] actual = derive(password, salt, parsedIterations, expected.length);
            return MessageDigest.isEqual(actual, expected);
        } catch (IllegalStateException exception) {
            return false;
        }
    }

    private static boolean isAcceptablePassword(String password) {
        return password != null
                && !password.isEmpty()
                && password.length() <= MAX_PASSWORD_LENGTH;
    }

    private static byte[] derive(
            String password,
            byte[] salt,
            int iterationCount,
            int outputLength
    ) {
        try {
            Mac mac = Mac.getInstance(HMAC_ALGORITHM);
            mac.init(new SecretKeySpec(
                    password.getBytes(StandardCharsets.UTF_8),
                    HMAC_ALGORITHM
            ));

            int blockCount = (outputLength + HASH_BYTES - 1) / HASH_BYTES;
            ByteBuffer output = ByteBuffer.allocate(blockCount * HASH_BYTES);
            for (int block = 1; block <= blockCount; block++) {
                mac.update(salt);
                mac.update(ByteBuffer.allocate(4).putInt(block).array());
                byte[] current = mac.doFinal();
                byte[] accumulated = Arrays.copyOf(current, current.length);

                for (int iteration = 1; iteration < iterationCount; iteration++) {
                    current = mac.doFinal(current);
                    for (int index = 0; index < accumulated.length; index++) {
                        accumulated[index] ^= current[index];
                    }
                }
                output.put(accumulated);
            }

            return Arrays.copyOf(output.array(), outputLength);
        } catch (GeneralSecurityException exception) {
            throw new IllegalStateException("当前运行环境不支持 PBKDF2", exception);
        }
    }

    private static String encode(byte[] value) {
        return Base64.getEncoder().withoutPadding().encodeToString(value);
    }

    private static byte[] decode(String value) {
        int padding = (4 - value.length() % 4) % 4;
        return Base64.getDecoder().decode(value + "=".repeat(padding));
    }
}

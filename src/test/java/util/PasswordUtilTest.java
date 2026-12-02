package util;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

import static org.junit.jupiter.api.Assertions.assertAll;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

@DisplayName("PasswordUtil Unit Tests")
class PasswordUtilTest {

    @Nested
    @DisplayName("hashPassword()")
    class HashPassword {

        @Test
        @DisplayName("should produce valid PBKDF2 format with unique salt per call")
        void shouldProduceValidSaltedHash_whenRawPasswordIsValid() {
            // Arrange
            String raw = "SecretPass@2026";

            // Act
            String hash1 = PasswordUtil.hashPassword(raw);
            String hash2 = PasswordUtil.hashPassword(raw);

            // Assert
            assertAll("Salted PBKDF2 hash format and uniqueness",
                    () -> assertTrue(PasswordUtil.isHashed(hash1), "Hash should start with pbkdf2$"),
                    () -> assertEquals(4, hash1.split("\\$").length, "Hash must contain 4 $-delimited segments"),
                    () -> assertNotEquals(hash1, hash2, "Same password must produce distinct salted hashes"),
                    () -> assertNotEquals(raw, hash1, "Hash must not equal raw password")
            );
        }

        @Test
        @DisplayName("should not double-hash an already hashed password")
        void shouldReturnSameHash_whenInputIsAlreadyHashed() {
            // Arrange
            String existingHash = PasswordUtil.hashPassword("admin123");

            // Act
            String result = PasswordUtil.hashPassword(existingHash);

            // Assert
            assertEquals(existingHash, result);
        }

        @ParameterizedTest
        @NullAndEmptySource
        @DisplayName("should throw IllegalArgumentException when password is null or empty")
        void shouldThrowIllegalArgumentException_whenPasswordIsNullOrEmpty(String invalidPassword) {
            // Act & Assert
            assertThrows(
                    IllegalArgumentException.class,
                    () -> PasswordUtil.hashPassword(invalidPassword)
            );
        }
    }

    @Nested
    @DisplayName("verifyPassword()")
    class VerifyPassword {

        @Test
        @DisplayName("should return true for matching password and false for wrong password")
        void shouldVerifyHashedPasswordAccurately() {
            // Arrange
            String raw = "NhaTro#2026!";
            String storedHash = PasswordUtil.hashPassword(raw);

            // Act & Assert
            assertAll("Password verification against PBKDF2 hash",
                    () -> assertTrue(PasswordUtil.verifyPassword(raw, storedHash)),
                    () -> assertFalse(PasswordUtil.verifyPassword("WrongPass!", storedHash)),
                    () -> assertFalse(PasswordUtil.verifyPassword("nhatro#2026!", storedHash))
            );
        }

        @Test
        @DisplayName("should support legacy plain-text stored password fallback")
        void shouldVerifyLegacyPlainTextPassword() {
            // Arrange
            String legacyStored = "123456";

            // Act & Assert
            assertAll("Legacy plain-text verification",
                    () -> assertTrue(PasswordUtil.verifyPassword("123456", legacyStored)),
                    () -> assertFalse(PasswordUtil.verifyPassword("654321", legacyStored))
            );
        }

        @ParameterizedTest
        @ValueSource(strings = {"pbkdf2$invalid", "pbkdf2$notanumber$aa$bb", "pbkdf2$65536$!!!$???"})
        @DisplayName("should return false when stored hash is malformed")
        void shouldReturnFalse_whenStoredHashIsMalformed(String malformedHash) {
            // Act & Assert
            assertFalse(PasswordUtil.verifyPassword("123456", malformedHash));
        }

        @Test
        @DisplayName("should return false when raw or stored password is null")
        void shouldReturnFalse_whenInputsAreNull() {
            // Act & Assert
            assertAll("Null safety checks",
                    () -> assertFalse(PasswordUtil.verifyPassword(null, "123456")),
                    () -> assertFalse(PasswordUtil.verifyPassword("123456", null)),
                    () -> assertFalse(PasswordUtil.verifyPassword(null, null))
            );
        }
    }
}

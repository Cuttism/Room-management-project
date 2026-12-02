package util;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;

import static org.junit.jupiter.api.Assertions.assertAll;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

@DisplayName("CsrfUtil Unit Tests")
class CsrfUtilTest {

    @Nested
    @DisplayName("generateToken()")
    class GenerateToken {

        @Test
        @DisplayName("should generate unique URL-safe Base64 tokens of expected length")
        void shouldGenerateUniqueUrlSafeTokens() {
            // Act
            String token1 = CsrfUtil.generateToken();
            String token2 = CsrfUtil.generateToken();

            // Assert
            assertAll("Generated CSRF token properties",
                    () -> assertNotNull(token1),
                    () -> assertTrue(token1.length() >= 40, "32-byte Base64URL token should be 43 chars"),
                    () -> assertTrue(token1.matches("^[A-Za-z0-9_-]+$"), "Token must be URL-safe Base64"),
                    () -> assertNotEquals(token1, token2, "Consecutive tokens must be unique")
            );
        }
    }

    @Nested
    @DisplayName("isValidToken()")
    class IsValidToken {

        @Test
        @DisplayName("should return true when expected and provided tokens match exactly")
        void shouldReturnTrue_whenTokensMatch() {
            // Arrange
            String token = CsrfUtil.generateToken();

            // Act
            boolean valid = CsrfUtil.isValidToken(token, new String(token));

            // Assert
            assertTrue(valid);
        }

        @Test
        @DisplayName("should return false when tokens do not match")
        void shouldReturnFalse_whenTokensDiffer() {
            // Arrange
            String expected = CsrfUtil.generateToken();
            String different = CsrfUtil.generateToken();

            // Act & Assert
            assertAll("Mismatch rejection",
                    () -> assertFalse(CsrfUtil.isValidToken(expected, different)),
                    () -> assertFalse(CsrfUtil.isValidToken(expected, expected.substring(0, expected.length() - 1)))
            );
        }

        @ParameterizedTest
        @NullAndEmptySource
        @DisplayName("should return false when provided token is null or empty")
        void shouldReturnFalse_whenProvidedTokenIsNullOrEmpty(String provided) {
            // Arrange
            String expected = CsrfUtil.generateToken();

            // Act & Assert
            assertFalse(CsrfUtil.isValidToken(expected, provided));
        }

        @ParameterizedTest
        @NullAndEmptySource
        @DisplayName("should return false when expected session token is null or empty")
        void shouldReturnFalse_whenExpectedTokenIsNullOrEmpty(String expected) {
            // Act & Assert
            assertFalse(CsrfUtil.isValidToken(expected, "some-submitted-token"));
        }
    }
}

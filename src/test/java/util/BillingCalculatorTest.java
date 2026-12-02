package util;

import java.math.BigDecimal;
import java.time.LocalDate;
import model.ServiceRate;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import static org.junit.jupiter.api.Assertions.assertAll;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

@DisplayName("BillingCalculator Unit Tests")
class BillingCalculatorTest {

    private ServiceRate standardRates;

    @BeforeEach
    void setUp() {
        standardRates = new ServiceRate(
                1,
                new BigDecimal("3500"),   // electricity per kWh
                new BigDecimal("20000"),  // water per m3
                new BigDecimal("100000"), // internet
                new BigDecimal("30000")   // trash
        );
    }

    @Nested
    @DisplayName("calculateUsageDelta()")
    class CalculateUsageDelta {

        @ParameterizedTest(name = "[{index}] old={0}, new={1} => delta={2}")
        @CsvSource({
                "100, 150, 50",
                "100, 100, 0",
                "150, 100, 0",
                "0, 25, 25"
        })
        @DisplayName("should clamp negative meter deltas to zero")
        void shouldComputeNonNegativeUsageDelta(int oldVal, int newVal, int expected) {
            // Act
            int actual = BillingCalculator.calculateUsageDelta(oldVal, newVal);

            // Assert
            assertEquals(expected, actual);
        }
    }

    @Nested
    @DisplayName("calculateMonthlyTotal()")
    class CalculateMonthlyTotal {

        @Test
        @DisplayName("should sum room rent, electricity, water, internet, and trash accurately")
        void shouldCalculateMonthlyInvoiceTotal() {
            // Arrange
            BigDecimal roomPrice = new BigDecimal("3000000");

            // Act: 100 kWh * 3500 = 350,000; 5 m3 * 20000 = 100,000; services = 130,000 => total = 3,580,000
            BigDecimal total = BillingCalculator.calculateMonthlyTotal(
                    roomPrice, 200, 300, 10, 15, standardRates
            );

            // Assert
            assertEquals(0, new BigDecimal("3580000").compareTo(total));
        }

        @Test
        @DisplayName("should ignore negative utility delta and charge base rent plus fixed fees")
        void shouldClampNegativeReadingsToZeroInMonthlyTotal() {
            // Arrange
            BigDecimal roomPrice = new BigDecimal("2500000");

            // Act: negative deltas become 0 => 2,500,000 + 130,000 = 2,630,000
            BigDecimal total = BillingCalculator.calculateMonthlyTotal(
                    roomPrice, 500, 400, 30, 20, standardRates
            );

            // Assert
            assertEquals(0, new BigDecimal("2630000").compareTo(total));
        }

        @Test
        @DisplayName("should throw IllegalArgumentException when ServiceRate is null")
        void shouldThrowException_whenRatesAreNull() {
            // Act & Assert
            assertThrows(
                    IllegalArgumentException.class,
                    () -> BillingCalculator.calculateMonthlyTotal(
                            new BigDecimal("3000000"), 0, 10, 0, 2, null
                    )
            );
        }
    }

    @Nested
    @DisplayName("calculateOccupiedDays()")
    class CalculateOccupiedDays {

        @ParameterizedTest(name = "[{index}] start={0}, end={1} => {2} days")
        @CsvSource({
                "2026-01-01, 2026-05-15, 15",
                "2026-05-10, 2026-05-15, 6",
                "2026-05-15, 2026-05-15, 1",
                "2026-01-01, 2026-05-31, 30",
                "2026-05-20, 2026-05-10, 0"
        })
        @DisplayName("should compute occupied days in final month with 0..30 bounds")
        void shouldCalculateOccupiedDaysBoundaries(String startIso, String endIso, long expectedDays) {
            // Arrange
            LocalDate start = LocalDate.parse(startIso);
            LocalDate end = LocalDate.parse(endIso);

            // Act
            long days = BillingCalculator.calculateOccupiedDays(start, end);

            // Assert
            assertEquals(expectedDays, days);
        }
    }

    @Nested
    @DisplayName("calculateSettlement()")
    class CalculateSettlement {

        @Test
        @DisplayName("should compute positive refund when deposit exceeds pro-rated charges")
        void shouldComputePositiveRefund_whenDepositExceedsTotalUsage() {
            // Arrange: Room 3,000,000 / 30 = 100,000/day; 15 days => 1,500,000
            // Elec: 40 kWh * 3,500 = 140,000; Water: 3 m3 * 20,000 = 60,000; Service = 130,000
            // Total usage = 1,830,000; Deposit = 3,000,000 => Refund = +1,170,000
            BigDecimal basePrice = new BigDecimal("3000000");
            BigDecimal deposit = new BigDecimal("3000000");

            // Act
            BillingCalculator.SettlementBreakdown result = BillingCalculator.calculateSettlement(
                    basePrice, deposit,
                    LocalDate.of(2026, 1, 1),
                    LocalDate.of(2026, 5, 15),
                    100, 140, 20, 23,
                    standardRates
            );

            // Assert
            assertAll("Settlement breakdown with positive refund",
                    () -> assertEquals(15L, result.getOccupiedDays()),
                    () -> assertEquals(0, new BigDecimal("1500000").compareTo(result.getProRatedRoomFee())),
                    () -> assertEquals(40, result.getUsedElec()),
                    () -> assertEquals(0, new BigDecimal("140000").compareTo(result.getElecFee())),
                    () -> assertEquals(3, result.getUsedWater()),
                    () -> assertEquals(0, new BigDecimal("60000").compareTo(result.getWaterFee())),
                    () -> assertEquals(0, new BigDecimal("130000").compareTo(result.getServiceFee())),
                    () -> assertEquals(0, new BigDecimal("1830000").compareTo(result.getTotalUsage())),
                    () -> assertEquals(0, new BigDecimal("1170000").compareTo(result.getRefundAmount()))
            );
        }

        @Test
        @DisplayName("should compute negative refund (tenant owes extra) when charges exceed deposit")
        void shouldComputeNegativeRefund_whenUsageExceedsDeposit() {
            // Arrange: 30 days = 3,000,000; Elec 200*3500 = 700,000; Water 10*20000 = 200,000; Service = 130,000
            // Total = 4,030,000; Deposit = 3,000,000 => Refund = -1,030,000
            BillingCalculator.SettlementBreakdown result = BillingCalculator.calculateSettlement(
                    new BigDecimal("3000000"),
                    new BigDecimal("3000000"),
                    LocalDate.of(2026, 1, 1),
                    LocalDate.of(2026, 5, 31),
                    0, 200, 0, 10,
                    standardRates
            );

            // Assert
            assertAll("Settlement breakdown when tenant owes extra",
                    () -> assertEquals(30L, result.getOccupiedDays()),
                    () -> assertEquals(0, new BigDecimal("4030000").compareTo(result.getTotalUsage())),
                    () -> assertEquals(0, new BigDecimal("-1030000").compareTo(result.getRefundAmount()))
            );
        }

        @Test
        @DisplayName("should waive fixed service fees when occupied days is zero")
        void shouldWaiveServiceFee_whenOccupiedDaysIsZero() {
            // Arrange: end date is before contract start date => 0 occupied days
            BillingCalculator.SettlementBreakdown result = BillingCalculator.calculateSettlement(
                    new BigDecimal("3000000"),
                    new BigDecimal("3000000"),
                    LocalDate.of(2026, 6, 10),
                    LocalDate.of(2026, 6, 5),
                    100, 100, 10, 10,
                    standardRates
            );

            // Assert
            assertAll("Zero occupied days settlement",
                    () -> assertEquals(0L, result.getOccupiedDays()),
                    () -> assertEquals(0, BigDecimal.ZERO.compareTo(result.getServiceFee())),
                    () -> assertEquals(0, BigDecimal.ZERO.compareTo(result.getTotalUsage())),
                    () -> assertEquals(0, new BigDecimal("3000000").compareTo(result.getRefundAmount()))
            );
        }
    }
}

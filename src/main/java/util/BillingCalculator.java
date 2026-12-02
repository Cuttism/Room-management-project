package util;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import model.ServiceRate;

/**
 * Pure domain calculation helper for monthly utility billing and early/on-time contract settlement.
 */
public final class BillingCalculator {

    private static final BigDecimal DAYS_PER_BILLING_MONTH = new BigDecimal("30");

    private BillingCalculator() {
    }

    /**
     * Immutable result of a contract settlement calculation.
     */
    public static final class SettlementBreakdown {
        private final long occupiedDays;
        private final BigDecimal proRatedRoomFee;
        private final int usedElec;
        private final BigDecimal elecFee;
        private final int usedWater;
        private final BigDecimal waterFee;
        private final BigDecimal serviceFee;
        private final BigDecimal totalUsage;
        private final BigDecimal deposit;
        private final BigDecimal refundAmount;

        public SettlementBreakdown(long occupiedDays, BigDecimal proRatedRoomFee,
                                   int usedElec, BigDecimal elecFee,
                                   int usedWater, BigDecimal waterFee,
                                   BigDecimal serviceFee, BigDecimal totalUsage,
                                   BigDecimal deposit, BigDecimal refundAmount) {
            this.occupiedDays = occupiedDays;
            this.proRatedRoomFee = proRatedRoomFee;
            this.usedElec = usedElec;
            this.elecFee = elecFee;
            this.usedWater = usedWater;
            this.waterFee = waterFee;
            this.serviceFee = serviceFee;
            this.totalUsage = totalUsage;
            this.deposit = deposit;
            this.refundAmount = refundAmount;
        }

        public long getOccupiedDays() { return occupiedDays; }
        public BigDecimal getProRatedRoomFee() { return proRatedRoomFee; }
        public int getUsedElec() { return usedElec; }
        public BigDecimal getElecFee() { return elecFee; }
        public int getUsedWater() { return usedWater; }
        public BigDecimal getWaterFee() { return waterFee; }
        public BigDecimal getServiceFee() { return serviceFee; }
        public BigDecimal getTotalUsage() { return totalUsage; }
        public BigDecimal getDeposit() { return deposit; }
        public BigDecimal getRefundAmount() { return refundAmount; }
    }

    /**
     * Calculates non-negative utility usage from previous and current meter readings.
     */
    public static int calculateUsageDelta(int oldReading, int newReading) {
        return Math.max(0, newReading - oldReading);
    }

    /**
     * Calculates total monthly invoice amount (base room price + electricity + water + fixed services).
     */
    public static BigDecimal calculateMonthlyTotal(BigDecimal roomPrice,
                                                   int oldElec, int newElec,
                                                   int oldWater, int newWater,
                                                   ServiceRate rates) {
        if (rates == null) {
            throw new IllegalArgumentException("ServiceRate must not be null");
        }
        BigDecimal safeRoomPrice = roomPrice != null ? roomPrice : BigDecimal.ZERO;
        int usedElec = calculateUsageDelta(oldElec, newElec);
        int usedWater = calculateUsageDelta(oldWater, newWater);

        BigDecimal elecFee = safeAmount(rates.getElectricityPerKwh()).multiply(BigDecimal.valueOf(usedElec));
        BigDecimal waterFee = safeAmount(rates.getWaterPerM3()).multiply(BigDecimal.valueOf(usedWater));
        BigDecimal serviceFee = safeAmount(rates.getInternetFee()).add(safeAmount(rates.getTrashFee()));

        return safeRoomPrice.add(elecFee).add(waterFee).add(serviceFee);
    }

    /**
     * Calculates occupied days in the final billing month, capped at 30 days.
     */
    public static long calculateOccupiedDays(LocalDate contractStart, LocalDate actualEndDate) {
        LocalDate endLocal = (actualEndDate != null) ? actualEndDate : LocalDate.now();
        LocalDate billingPeriodStart = endLocal.withDayOfMonth(1);
        if (contractStart != null && contractStart.isAfter(billingPeriodStart)) {
            billingPeriodStart = contractStart;
        }
        if (endLocal.isBefore(billingPeriodStart)) {
            return 0L;
        }
        return Math.min(30L, ChronoUnit.DAYS.between(billingPeriodStart, endLocal) + 1L);
    }

    /**
     * Computes pro-rated final settlement charges and deposit refund (or extra balance due).
     */
    public static SettlementBreakdown calculateSettlement(BigDecimal basePrice,
                                                          BigDecimal depositAmount,
                                                          LocalDate contractStart,
                                                          LocalDate actualEndDate,
                                                          int oldElec, int finalElec,
                                                          int oldWater, int finalWater,
                                                          ServiceRate rates) {
        if (rates == null) {
            throw new IllegalArgumentException("ServiceRate must not be null");
        }
        BigDecimal safeBasePrice = safeAmount(basePrice);
        BigDecimal safeDeposit = safeAmount(depositAmount);
        long days = calculateOccupiedDays(contractStart, actualEndDate);

        BigDecimal dailyRate = safeBasePrice.divide(DAYS_PER_BILLING_MONTH, 2, RoundingMode.HALF_UP);
        BigDecimal proRatedRoomFee = dailyRate.multiply(BigDecimal.valueOf(days));

        int usedElec = calculateUsageDelta(oldElec, finalElec);
        int usedWater = calculateUsageDelta(oldWater, finalWater);

        BigDecimal elecFee = safeAmount(rates.getElectricityPerKwh()).multiply(BigDecimal.valueOf(usedElec));
        BigDecimal waterFee = safeAmount(rates.getWaterPerM3()).multiply(BigDecimal.valueOf(usedWater));
        BigDecimal serviceFee = (days > 0)
                ? safeAmount(rates.getInternetFee()).add(safeAmount(rates.getTrashFee()))
                : BigDecimal.ZERO;

        BigDecimal totalUsage = proRatedRoomFee.add(elecFee).add(waterFee).add(serviceFee);
        BigDecimal refundAmount = safeDeposit.subtract(totalUsage);

        return new SettlementBreakdown(
                days, proRatedRoomFee, usedElec, elecFee,
                usedWater, waterFee, serviceFee, totalUsage, safeDeposit, refundAmount
        );
    }

    private static BigDecimal safeAmount(BigDecimal value) {
        return value != null ? value : BigDecimal.ZERO;
    }
}

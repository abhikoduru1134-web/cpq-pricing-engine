/**
 * Pure pricing calculator: sites x visits x duration -> line DTOs.
 * No SOQL/DML. Rates are EXAMPLE demonstration values only —
 * in production, load rates from Custom Metadata / CPQ price rules.
 */
public with sharing class PricingCalculator {

    public class PricingException extends Exception {}

    public class RateCard {
        public Decimal costPerVisit = 250;          // EXAMPLE
        public Decimal costPerSiteMonth = 1000;     // EXAMPLE
        public Decimal setupFeePerSite = 500;       // EXAMPLE
    }

    public class Inputs {
        public Integer siteCount;
        public Integer visitsPerSite;
        public Integer durationMonths;
        public Inputs(Integer siteCount, Integer visitsPerSite, Integer durationMonths) {
            this.siteCount = siteCount;
            this.visitsPerSite = visitsPerSite;
            this.durationMonths = durationMonths;
        }
    }

    public class LineDTO {
        public String description;
        public Decimal quantity;
        public Decimal unitPrice;
        public Decimal total;
        public LineDTO(String description, Decimal quantity, Decimal unitPrice) {
            this.description = description;
            this.quantity = quantity;
            this.unitPrice = unitPrice;
            this.total = quantity * unitPrice;
        }
    }

    public class Result {
        public List<LineDTO> lines = new List<LineDTO>();
        public Decimal grandTotal = 0;
    }

    public static Result calculate(Inputs inputs) {
        return calculate(inputs, new RateCard());
    }

    public static Result calculate(Inputs inputs, RateCard rates) {
        if (inputs == null) throw new PricingException('Inputs are required.');
        if (inputs.siteCount == null || inputs.siteCount <= 0) {
            throw new PricingException('siteCount must be greater than zero.');
        }
        if (inputs.visitsPerSite == null || inputs.visitsPerSite < 0) {
            throw new PricingException('visitsPerSite cannot be negative.');
        }
        if (inputs.durationMonths == null || inputs.durationMonths <= 0) {
            throw new PricingException('durationMonths must be greater than zero.');
        }
        Result r = new Result();
        Decimal totalVisits = inputs.siteCount * inputs.visitsPerSite;
        Decimal siteMonths = inputs.siteCount * inputs.durationMonths;
        r.lines.add(new LineDTO('Site setup (example)', inputs.siteCount, rates.setupFeePerSite));
        r.lines.add(new LineDTO('Monitoring visits (example)', totalVisits, rates.costPerVisit));
        r.lines.add(new LineDTO('Site management per month (example)', siteMonths, rates.costPerSiteMonth));
        for (LineDTO line : r.lines) r.grandTotal += line.total;
        return r;
    }
}

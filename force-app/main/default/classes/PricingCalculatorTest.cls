@IsTest
private class PricingCalculatorTest {

    @IsTest
    static void handVerifiedMath() {
        // 10 sites x 6 visits x $250 = $15,000; 10 x 12 mo x $1,000 = $120,000; setup 10 x $500 = $5,000
        PricingCalculator.Result r = PricingCalculator.calculate(
            new PricingCalculator.Inputs(10, 6, 12));
        System.assertEquals(3, r.lines.size());
        System.assertEquals(140000, r.grandTotal, 'Synthetic hand-check: 5000 + 15000 + 120000');
    }

    @IsTest
    static void rejectsInvalidInputs() {
        try {
            PricingCalculator.calculate(new PricingCalculator.Inputs(0, 6, 12));
            System.assert(false, 'Expected PricingException for zero sites');
        } catch (PricingCalculator.PricingException e) {
            System.assert(e.getMessage().contains('siteCount'));
        }
        try {
            PricingCalculator.calculate(new PricingCalculator.Inputs(10, 6, 0));
            System.assert(false, 'Expected PricingException for zero duration');
        } catch (PricingCalculator.PricingException e) {
            System.assert(e.getMessage().contains('durationMonths'));
        }
    }

    @IsTest
    static void writerCreatesLines() {
        Account acc = new Account(Name = 'Synthetic Pricing Account');
        insert acc;
        Opportunity opp = new Opportunity(
            Name = 'Synthetic Pricing Opp', AccountId = acc.Id,
            StageName = 'Qualification', CloseDate = Date.today().addDays(30)
        );
        insert opp;
        Quote q = new Quote(Name = 'Synthetic Quote', OpportunityId = opp.Id);
        insert q;

        Id stdPbId = Test.getStandardPricebookId();
        Product2 prod = new Product2(Name = 'Synthetic Service', IsActive = true);
        insert prod;
        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = stdPbId, Product2Id = prod.Id, UnitPrice = 1, IsActive = true
        );
        insert pbe;

        PricingCalculator.Result r = PricingCalculator.calculate(
            new PricingCalculator.Inputs(2, 3, 4));
        Map<String, Id> mapping = new Map<String, Id>();
        for (PricingCalculator.LineDTO dto : r.lines) mapping.put(dto.description, pbe.Id);

        Test.startTest();
        List<QuoteLineItem> written = QuoteLineWriter.writeLines(q.Id, r.lines, mapping);
        Test.stopTest();

        System.assertEquals(3, written.size());
        System.assertEquals(3, [SELECT COUNT() FROM QuoteLineItem WHERE QuoteId = :q.Id]);
    }
}

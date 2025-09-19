import { Clarinet, Tx, Chain, Account, types } from 'https://deno.land/x/clarinet@v1.5.0/index.ts';
import { assertEquals } from 'https://deno.land/std@0.170.0/testing/asserts.ts';

Clarinet.test({
  name: "Verify token exchange contract core functionality",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const deployer = accounts.get('deployer')!;
    const trader1 = accounts.get('wallet_1')!;
    const trader2 = accounts.get('wallet_2')!;

    // Test order creation for buy order
    let block = chain.mineBlock([
      Tx.contractCall(
        'token-exchange', 
        'create-order', 
        [
          types.uint(1),  // Buy order
          types.ascii('STX'),
          types.ascii('USDA'),
          types.uint(1000),
          types.uint(10)
        ],
        trader1.address
      )
    ]);

    // Verify order creation succeeded
    assertEquals(block.height, 2);
    assertEquals(block.receipts.length, 1);
    block.receipts[0].result.expectOk();

    // Test order creation for sell order
    block = chain.mineBlock([
      Tx.contractCall(
        'token-exchange', 
        'create-order', 
        [
          types.uint(2),  // Sell order
          types.ascii('STX'),
          types.ascii('USDA'),
          types.uint(500),
          types.uint(11)
        ],
        trader2.address
      )
    ]);

    // Verify order creation succeeded
    assertEquals(block.receipts.length, 1);
    block.receipts[0].result.expectOk();

    // Fetch order details
    const orderDetails1 = chain.callReadOnlyFn(
      'token-exchange', 
      'get-order-details', 
      [
        types.ascii(block.receipts[0].result.expectOk().replace('"', '')), 
        types.ascii('STXUSDA')
      ],
      trader2.address
    );

    // Additional tests can be added for trade execution, order cancellation, etc.
  }
});

Clarinet.test({
  name: "Validate order creation constraints",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const trader1 = accounts.get('wallet_1')!;

    // Test invalid order type
    let block = chain.mineBlock([
      Tx.contractCall(
        'token-exchange', 
        'create-order', 
        [
          types.uint(3),  // Invalid order type
          types.ascii('STX'),
          types.ascii('USDA'),
          types.uint(1000),
          types.uint(10)
        ],
        trader1.address
      )
    ]);

    // Verify order creation failed
    assertEquals(block.receipts.length, 1);
    block.receipts[0].result.expectErr();
  }
});
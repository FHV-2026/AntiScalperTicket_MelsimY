import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("AntiScalpTicketsModule", (m) => {
    const tickets = m.contract("AntiScalpTickets", [
        "FHV Blockchain Party", // eventName
        1000000000000000n,      // ticketPrice: 0.001 ETH in wei
        50n,                    // maxTickets: 50 tickets
    ]);

    return { tickets };
});
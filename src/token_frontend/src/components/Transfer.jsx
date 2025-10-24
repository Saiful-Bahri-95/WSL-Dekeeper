import React, { useEffect } from "react";
import { Principal } from "@dfinity/principal";
import { canisterId, createActor  } from "../../../declarations/token_backend";
import { AuthClient } from "@dfinity/auth-client";

function Transfer() {

  const [recepientID, setID] = React.useState("");
  const [amount, setAmount] = React.useState("");
  const [Transfer, setTransfer] = React.useState("Transfer");
  const [isHidden, setIsHidden] = React.useState(true);
  const [isDisabled, setDisable] = React.useState(false);

  useEffect(() => {
    if (!isHidden) {
      const timer = setTimeout(() => {
        setIsHidden(true);
      }, 5000);
      return () => clearTimeout(timer);
    }
  }, [isHidden]);


  async function handleClick() {
    setDisable(true);
    const recepient = Principal.fromText(recepientID); //jenisnya text
    const amountToTransfer = Number(amount); // jenisnya number

    const authClient = await AuthClient.create();
    const identity = authClient.getIdentity();
    const authenticatedCanister = createActor(canisterId, {
      agentOptions: {
        identity,
      },
    });

    const result = await authenticatedCanister.transfer(recepient, amountToTransfer); //identitasnya di pisah antara text dan number
    setTransfer(result);
    setIsHidden(false);
    setDisable(false);
    setID("");
    setAmount("");
  }

  return (
    <div className="window white">
      <div className="transfer">
        <fieldset>
          <legend>To Account:</legend>
          <ul>
            <li>
              <input
                type="text"
                id="transfer-to-id"
                value={recepientID}
                onChange={(e) => setID(e.target.value)}
              />
            </li>
          </ul>
        </fieldset>
        <fieldset>
          <legend>Amount:</legend>
          <ul>
            <li>
              <input
                type="number"
                id="amount"
                value={amount}
                onChange={(e) => setAmount(e.target.value)}
              />
            </li>
          </ul>
        </fieldset>
        <p className="trade-buttons">
          <button
            id="btn-transfer"
            onClick={handleClick}
            disabled={isDisabled}
          >
            Transfer
          </button>
        </p>
        {!isHidden && (
          <p>{Transfer}</p>
        )}
      </div>
    </div>
  );
}

export default Transfer;

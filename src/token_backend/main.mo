import Principal "mo:base/Principal";
import HashMap "mo:base/HashMap";
import Nat "mo:base/Nat";
import Debug "mo:base/Debug";
import Iter "mo:base/Iter";

persistent actor token {
  transient let owner : Principal = Principal.fromText("4mcms-nq6cs-4kip2-oa654-twpgt-brp6p-ejqww-fdjxz-2wsfh-jazyn-nqe");
  transient let totalSupply : Nat = 1000000000;
  transient let symbol : Text = "IMC";

  private var balanceEntries : [(Principal, Nat)] = [];

  private transient var balances = HashMap.HashMap<Principal, Nat>(1, Principal.equal, Principal.hash);
  if(balances.size() < 1) {
      balances.put(owner, totalSupply);
  };

  public query func balanceOf(who : Principal) : async Nat {
    let balance = switch (balances.get(who)) {
      case null { 0 };
      case (?result) { result };
    };
    return balance;
  };

  public query func getSymbol() : async Text {
    return symbol;
  };

  public shared(msg) func payOut() : async Text {
    Debug.print(debug_show (msg.caller));
    if (balances.get(msg.caller) == null) {
      let amount = 10000;
      let result = await transfer(msg.caller, amount);
      return result;
    } else {
      return "You already have tokens in your account.";
    };
  };

  public shared(msg) func transfer(to : Principal, amount : Nat) : async Text {
    let fromBalance = await balanceOf(msg.caller);
    if (fromBalance > amount) {

      let newFromBalance : Nat = fromBalance - amount;
      balances.put(msg.caller, newFromBalance);

      let toBalance = await balanceOf(to);
      let newToBalance : Nat = toBalance + amount;
      balances.put(to, newToBalance);
      return "Transfer successful: " # Nat.toText(amount) # " " # symbol # ".";
    } else {
      return "Transfer failed: Insufficient balance.";
    };
  };

  system func preupgrade(){
    balanceEntries := Iter.toArray(balances.entries());
  };

  system func postupgrade() {
    balances := HashMap.fromIter<Principal, Nat>(balanceEntries.vals(), 1, Principal.equal, Principal.hash);
  };

};

// cara mendapatkan principal owner (di ubuntu ketik / di terminal vscode) dfx identity get-principal, atau baca README.md

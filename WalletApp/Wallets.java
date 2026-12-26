package BackEnd.WalletApp;
import java.math.BigDecimal;

public class Wallets {
    //attributs
    private int id;
    private int user_id;
    private String currency_code;//devise ('XAF')
    private BigDecimal balance;//Solde
    //constructeurs du portefeuille lu dans My SQL
    public Wallets(int id, int user_id, String currency_code, BigDecimal balance){
        this.id = id;
        this.user_id = user_id;
        this.currency_code = currency_code;
        this.balance = balance;
    }
    //constructeur d'un nouveau nouveau portefeuille: solde a 0 l'id sera donne par MySQL
    public Wallets(int user_id, String currency_code){
        this.user_id = user_id;
        this.currency_code = currency_code;
        this.balance = new BigDecimal("0.00");
    }
    //getters de ce qu'on doit afficher
    public int getId(){return id;}
    public int getUser_id(){return user_id;}
    public String getCurrency_code(){return currency_code;}
    public BigDecimal getBalance(){return  balance;}
    //setters
    public void setId(int id){this.id = id;}
    //Action que le portefeuille doit faire (Methodes)
    public boolean peutCouvrir(BigDecimal montant){
        return balance.compareTo(montant) >= 0;
    }
    public void crediter(BigDecimal montant){
        balance = balance.add(montant);
    }
    public void debiter(BigDecimal montant){
        if(!peutCouvrir(montant)){
            throw new IllegalArgumentException("Solde induffisant");
        }
        balance = balance.subtract(montant);
    }
}


    


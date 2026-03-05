//K3
SELECT mv.marque,
       mv.modele,
       COALESCE(SUM(v.quantite),0) AS nbre_pieces_vendus
FROM Modele_voiture mv
         LEFT JOIN Piece_auto p ON p.id_modele_voiture = mv.id
         LEFT JOIN Vente v ON v.id_piece_auto = p.id
GROUP BY mv.marque, mv.modele;


public List<ResultA> getPiecesParModele(Connection c) throws Exception {
    String sql = "SELECT mv.marque, mv.modele, COALESCE(SUM(v.quantite),0) AS nbre_pieces_vendus " +
                 "FROM Modele_voiture mv " +
                 "LEFT JOIN Piece_auto p ON p.id_modele_voiture = mv.id " +
                 "LEFT JOIN Vente v ON v.id_piece_auto = p.id " +
                 "GROUP BY mv.marque, mv.modele";

PreparedStatement ps = c.prepareStatement(sql);
ResultSet rs = ps.executeQuery();

List<ResultA> list = new ArrayList<>();

while(rs.next()){
        ResultA r = new ResultA();
r.setMarque(rs.getString("marque"));
r.setModele(rs.getString("modele"));
r.setNbrePiecesVendus(rs.getInt("nbre_pieces_vendus"));
list.add(r);
}
    return list;
}

SELECT
    COALESCE(SUM(CASE WHEN mv.marque='KIA' THEN v.quantite END),0) AS nbre_piece_kia,
    COALESCE(SUM(CASE WHEN mv.marque='DAEWOO' THEN v.quantite END),0) AS nbre_piece_daewoo
FROM Vente v
         JOIN Piece_auto p ON p.id = v.id_piece_auto
         JOIN Modele_voiture mv ON mv.id = p.id_modele_voiture;

public ResultB getPiecesParMarque(Connection c) throws Exception {
    String sql = "SELECT " +
            "COALESCE(SUM(CASE WHEN mv.marque='KIA' THEN v.quantite END),0) AS nbre_piece_kia," +
            "COALESCE(SUM(CASE WHEN mv.marque='DAEWOO' THEN v.quantite END),0) AS nbre_piece_daewoo " +
            "FROM Vente v " +
            "JOIN Piece_auto p ON p.id = v.id_piece_auto " +
            "JOIN Modele_voiture mv ON mv.id = p.id_modele_voiture";

PreparedStatement ps = c.prepareStatement(sql);
ResultSet rs = ps.executeQuery();

ResultB r = new ResultB();

if(rs.next()){
        r.setKia(rs.getInt("nbre_piece_kia"));
r.setDaewoo(rs.getInt("nbre_piece_daewoo"));
}
    return r;
}

SELECT mv.marque,
       ROUND(SUM(v.quantite)*100.0 /
             (SELECT SUM(v2.quantite)
              FROM Vente v2
              WHERE v2.date < '2026-01-01'),2) AS pourcentage
FROM Vente v
         JOIN Piece_auto p ON p.id = v.id_piece_auto
         JOIN Modele_voiture mv ON mv.id = p.id_modele_voiture
WHERE v.date < '2026-01-01'
GROUP BY mv.marque;

public List<ResultC> getPourcentageMarque(Connection c) throws Exception {

    String sql = "SELECT mv.marque, " +
            "ROUND(SUM(v.quantite)*100.0 / " +
            "(SELECT SUM(v2.quantite) FROM Vente v2 WHERE v2.date < '2026-01-01'),2) AS pourcentage " +
            "FROM Vente v " +
            "JOIN Piece_auto p ON p.id = v.id_piece_auto " +
            "JOIN Modele_voiture mv ON mv.id = p.id_modele_voiture " +
            "WHERE v.date < '2026-01-01' " +
            "GROUP BY mv.marque";

PreparedStatement ps = c.prepareStatement(sql);
ResultSet rs = ps.executeQuery();

List<ResultC> list = new ArrayList<>();

while(rs.next()){
        ResultC r = new ResultC();
r.setMarque(rs.getString("marque"));
r.setPourcentage(rs.getDouble("pourcentage"));
list.add(r);
}
    return list;
}

---------------------------------------------------------------------------------------
//K1

SELECT mv.marque,
       mv.modele,
       COUNT(r.id) AS nbre_reparation
FROM Modele_voiture mv
         LEFT JOIN Reparation r ON r.id_modele_voiture = mv.id
GROUP BY mv.marque, mv.modele;

SELECT
    ROUND(COUNT(CASE WHEN mv.modele='RANGER' THEN 1 END)*100.0/COUNT(r.id),2) AS nbre_reparation_ranger,
    ROUND(COUNT(CASE WHEN mv.modele='EVEREST' THEN 1 END)*100.0/COUNT(r.id),2) AS nbre_reparation_everest,
    ROUND(COUNT(CASE WHEN mv.modele='YUKON' THEN 1 END)*100.0/COUNT(r.id),2) AS nbre_reparation_yukon,
    ROUND(COUNT(CASE WHEN mv.modele='RAM' THEN 1 END)*100.0/COUNT(r.id),2) AS nbre_reparation_ram
FROM Reparation r
         JOIN Modele_voiture mv ON mv.id = r.id_modele_voiture;

SELECT mv.marque,
       m.nom AS nom_mecanicien,
       COALESCE(SUM(r.cout),0) AS cout_reparation
FROM Mecanicien m
         CROSS JOIN Modele_voiture mv
         LEFT JOIN Reparation r
                   ON r.id_mecanicien = m.id
                       AND r.id_modele_voiture = mv.id
GROUP BY mv.marque, m.nom;

public List<ResultC> getCoutReparation(Connection c) throws Exception {

    String sql =
        "SELECT mv.marque, m.nom AS nom_mecanicien, COALESCE(SUM(r.cout),0) AS cout_reparation " +
        "FROM Mecanicien m " +
        "CROSS JOIN Modele_voiture mv " +
        "LEFT JOIN Reparation r ON r.id_mecanicien = m.id AND r.id_modele_voiture = mv.id " +
        "GROUP BY mv.marque, m.nom";

PreparedStatement ps = c.prepareStatement(sql);
ResultSet rs = ps.executeQuery();

List<ResultC> list = new ArrayList<>();

while(rs.next()){
        ResultC r = new ResultC();
r.setMarque(rs.getString("marque"));
r.setNomMecanicien(rs.getString("nom_mecanicien"));
r.setCoutReparation(rs.getDouble("cout_reparation"));
list.add(r);
}
    return list;
}

SELECT m.nom AS mecanicien,
       SUM(r.cout) AS cout_reparation_rapporte
FROM Mecanicien m
         LEFT JOIN Reparation r ON r.id_mecanicien = m.id
GROUP BY m.nom
ORDER BY cout_reparation_rapporte ASC
LIMIT 1;

public ResultD getMoinsRentable(Connection c) throws Exception {

    String sql =
        "SELECT m.nom AS mecanicien, SUM(r.cout) AS cout_reparation_rapporte " +
        "FROM Mecanicien m " +
        "LEFT JOIN Reparation r ON r.id_mecanicien = m.id " +
        "GROUP BY m.nom " +
        "ORDER BY cout_reparation_rapporte ASC " +
        "LIMIT 1";

PreparedStatement ps = c.prepareStatement(sql);
ResultSet rs = ps.executeQuery();

ResultD r = new ResultD();

if(rs.next()){
        r.setMecanicien(rs.getString("mecanicien"));
r.setCout(rs.getDouble("cout_reparation_rapporte"));
}

    return r;
}

-------------------------------------------------------------------------------------------
//K2

SELECT mv.marque,
       SUM(v.quantite) AS nbre_piece
FROM Vente v
         JOIN Piece_auto p ON p.id = v.id_piece_auto
         JOIN Modele_voiture mv ON mv.id = p.id_modele_voiture
GROUP BY mv.marque;

public List<ResultA> getPiecesParMarque(Connection c) throws Exception {

    String sql =
        "SELECT mv.marque, SUM(v.quantite) AS nbre_piece " +
        "FROM Vente v " +
        "JOIN Piece_auto p ON p.id = v.id_piece_auto " +
        "JOIN Modele_voiture mv ON mv.id = p.id_modele_voiture " +
        "GROUP BY mv.marque";

PreparedStatement ps = c.prepareStatement(sql);
ResultSet rs = ps.executeQuery();

List<ResultA> list = new ArrayList<>();

while(rs.next()){
        ResultA r = new ResultA();
r.setMarque(rs.getString("marque"));
r.setNombre(rs.getInt("nbre_piece"));
list.add(r);
}

    return list;
}

SELECT
    SUM(CASE WHEN mv.modele='GETZ' THEN v.quantite END) AS getz,
    SUM(CASE WHEN mv.modele='PRIDE' THEN v.quantite END) AS pride,
    SUM(CASE WHEN mv.modele='LACETTI' THEN v.quantite END) AS lacetti
FROM Vente v
         JOIN Piece_auto p ON p.id = v.id_piece_auto
         JOIN Modele_voiture mv ON mv.id = p.id_modele_voiture;

public ResultB getPiecesParModele(Connection c) throws Exception {

    String sql =
        "SELECT " +
        "SUM(CASE WHEN mv.modele='GETZ' THEN v.quantite END) AS getz," +
        "SUM(CASE WHEN mv.modele='PRIDE' THEN v.quantite END) AS pride," +
        "SUM(CASE WHEN mv.modele='LACETTI' THEN v.quantite END) AS lacetti " +
        "FROM Vente v " +
        "JOIN Piece_auto p ON p.id = v.id_piece_auto " +
        "JOIN Modele_voiture mv ON mv.id = p.id_modele_voiture";

PreparedStatement ps = c.prepareStatement(sql);
ResultSet rs = ps.executeQuery();

ResultB r = new ResultB();

if(rs.next()){
        r.setGetz(rs.getInt("getz"));
r.setPride(rs.getInt("pride"));
r.setLacetti(rs.getInt("lacetti"));
}

    return r;
}

SELECT SUM(v.quantite * p.prix) AS total_prix_kia
FROM Vente v
         JOIN Piece_auto p ON p.id = v.id_piece_auto
         JOIN Modele_voiture mv ON mv.id = p.id_modele_voiture
WHERE mv.marque = 'KIA';

public double getPrixTotalKia(Connection c) throws Exception {

    String sql =
        "SELECT SUM(v.quantite * p.prix) AS total_prix_kia " +
        "FROM Vente v " +
        "JOIN Piece_auto p ON p.id = v.id_piece_auto " +
        "JOIN Modele_voiture mv ON mv.id = p.id_modele_voiture " +
        "WHERE mv.marque='KIA'";

PreparedStatement ps = c.prepareStatement(sql);
ResultSet rs = ps.executeQuery();

if(rs.next()){
        return rs.getDouble("total_prix_kia");
}

    return 0;
}
-- MySQL dump 10.13  Distrib 8.0.43, for Win64 (x86_64)
--
-- Host: localhost    Database: crimepattern
-- ------------------------------------------------------
-- Server version	8.0.43

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `arrest`
--

DROP TABLE IF EXISTS `arrest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `arrest` (
  `arrest_id` int NOT NULL,
  `criminal_id` int NOT NULL,
  `officer_id` int NOT NULL,
  `crime_id` int NOT NULL,
  `arrest_date` date NOT NULL,
  PRIMARY KEY (`arrest_id`),
  KEY `criminal_id` (`criminal_id`),
  KEY `officer_id` (`officer_id`),
  KEY `crime_id` (`crime_id`),
  CONSTRAINT `arrest_ibfk_1` FOREIGN KEY (`criminal_id`) REFERENCES `criminal` (`criminal_id`),
  CONSTRAINT `arrest_ibfk_2` FOREIGN KEY (`officer_id`) REFERENCES `officer` (`officer_id`),
  CONSTRAINT `arrest_ibfk_3` FOREIGN KEY (`crime_id`) REFERENCES `crime` (`crime_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `arrest`
--

LOCK TABLES `arrest` WRITE;
/*!40000 ALTER TABLE `arrest` DISABLE KEYS */;
INSERT INTO `arrest` VALUES (1,1,101,1,'2024-01-15'),(2,2,102,2,'2024-01-18'),(3,3,103,3,'2024-01-23'),(4,4,104,4,'2024-01-26'),(5,5,105,5,'2024-02-02'),(6,6,106,6,'2024-02-09'),(7,7,107,7,'2024-02-12'),(8,8,108,8,'2024-02-15'),(9,9,109,9,'2024-02-21'),(10,10,110,10,'2024-02-26'),(11,11,101,11,'2024-03-02'),(12,12,102,12,'2024-03-06');
/*!40000 ALTER TABLE `arrest` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_prevent_duplicate_arrest` BEFORE INSERT ON `arrest` FOR EACH ROW BEGIN
    DECLARE arrest_count INT;
    SELECT COUNT(*) INTO arrest_count
    FROM arrest
    WHERE criminal_id = NEW.criminal_id 
    AND crime_id = NEW.crime_id;
    
    IF arrest_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Criminal already arrested for this crime!';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_validate_arrest_date` BEFORE INSERT ON `arrest` FOR EACH ROW BEGIN
    DECLARE crime_date DATE;
    SELECT D_O_C INTO crime_date
    FROM crime
    WHERE crime_id = NEW.crime_id;
    
    IF NEW.arrest_date < crime_date THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Arrest date cannot be before crime date!';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_log_new_arrest` AFTER INSERT ON `arrest` FOR EACH ROW BEGIN
    INSERT INTO audit_log (action_type, table_name, record_id, details)
    VALUES ('INSERT', 'arrest', NEW.arrest_id, 
            CONCAT('New arrest made: Criminal ID ', NEW.criminal_id, 
                   ', Officer ID ', NEW.officer_id, ', Crime ID ', NEW.crime_id));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `audit_log`
--

DROP TABLE IF EXISTS `audit_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `audit_log` (
  `log_id` int NOT NULL AUTO_INCREMENT,
  `action_type` varchar(50) DEFAULT NULL,
  `table_name` varchar(50) DEFAULT NULL,
  `record_id` int DEFAULT NULL,
  `action_date` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `details` text,
  PRIMARY KEY (`log_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `audit_log`
--

LOCK TABLES `audit_log` WRITE;
/*!40000 ALTER TABLE `audit_log` DISABLE KEYS */;
INSERT INTO `audit_log` VALUES (1,'INSERT','arrest',14,'2025-10-15 03:24:52','New arrest made: Criminal ID 2, Officer ID 102, Crime ID 1'),(2,'DELETE','crime_report',1,'2025-10-15 03:26:12','Report deleted: Crime ID 1, Victim ID 201'),(3,'DELETE','crime',13,'2025-11-02 04:39:25',NULL),(4,'UPDATE','crime',1,'2025-11-02 04:43:03',NULL),(5,'DELETE','location',24,'2025-11-02 04:46:01',NULL),(6,'UPDATE','location',23,'2025-11-02 04:47:46','{\'location_id\': \'23\', \'street_address\': \'Kakkan Street\', \'area\': \'Potheri\', \'city\': \'Chennai\', \'state\': \'Tamil Nadu\', \'pincode\': \'603203\', \'country\': \'India\', \'created_date\': \'2025-11-2\'}'),(7,'DELETE','crime',13,'2025-11-02 08:41:45',NULL);
/*!40000 ALTER TABLE `audit_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `crime`
--

DROP TABLE IF EXISTS `crime`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `crime` (
  `crime_id` int NOT NULL,
  `crime_type` varchar(100) NOT NULL,
  `D_O_C` date NOT NULL,
  `location` varchar(255) NOT NULL,
  `descript` text,
  PRIMARY KEY (`crime_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `crime`
--

LOCK TABLES `crime` WRITE;
/*!40000 ALTER TABLE `crime` DISABLE KEYS */;
INSERT INTO `crime` VALUES (1,'Chain Snatching','2024-01-16','Connaught Place, Delhi','Gold chain snatched from pedestrian'),(2,'Eve Teasing','2024-01-18','Brigade Road, Bangalore','Harassment of woman at bus stop'),(3,'House Breaking','2024-01-22','Salt Lake City, Kolkata','Breaking into flat during daytime'),(4,'Dowry Harassment','2024-01-25','Kothrud, Pune','Harassment for additional dowry'),(5,'Ganja Possession','2024-02-02','Worli, Mumbai','Possession of 50 grams cannabis'),(6,'ATM Fraud','2024-02-08','Jubilee Hills, Hyderabad','Skimming device found on ATM'),(7,'Domestic Violence','2024-02-12','Malviya Nagar, Jaipur','Physical assault by husband'),(8,'Drunk Driving','2024-02-15','IT Corridor, Bangalore','Driving under influence of alcohol'),(9,'Mobile Theft','2024-02-20','T Nagar, Chennai','Smartphone snatched from auto rickshaw'),(10,'Cyber Fraud','2024-02-25','Gachibowli, Hyderabad','UPI fraud through fake QR codes'),(11,'Illegal Parking','2024-03-01','Karol Bagh, Delhi','Vehicle parked in no-parking zone'),(12,'Rioting','2024-03-05','Dharavi, Mumbai','Community clash over water dispute');
/*!40000 ALTER TABLE `crime` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `crime_database_unnormalized`
--

DROP TABLE IF EXISTS `crime_database_unnormalized`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `crime_database_unnormalized` (
  `record_id` int NOT NULL AUTO_INCREMENT,
  `crime_id` int DEFAULT NULL,
  `crime_type` varchar(100) DEFAULT NULL,
  `crime_severity` varchar(20) DEFAULT NULL,
  `crime_ipc_section` varchar(50) DEFAULT NULL,
  `crime_date` date DEFAULT NULL,
  `crime_location` varchar(255) DEFAULT NULL,
  `crime_area` varchar(100) DEFAULT NULL,
  `crime_city` varchar(50) DEFAULT NULL,
  `crime_state` varchar(50) DEFAULT NULL,
  `crime_description` text,
  `criminal_id` int DEFAULT NULL,
  `criminal_name` varchar(100) DEFAULT NULL,
  `criminal_age` int DEFAULT NULL,
  `criminal_gender` varchar(10) DEFAULT NULL,
  `criminal_address` varchar(255) DEFAULT NULL,
  `criminal_city` varchar(50) DEFAULT NULL,
  `criminal_state` varchar(50) DEFAULT NULL,
  `criminal_previous_arrests` int DEFAULT NULL,
  `arrest_id` int DEFAULT NULL,
  `arrest_date` date DEFAULT NULL,
  `arrest_location` varchar(255) DEFAULT NULL,
  `officer_id` int DEFAULT NULL,
  `officer_name` varchar(100) DEFAULT NULL,
  `officer_rank` varchar(50) DEFAULT NULL,
  `officer_rank_level` int DEFAULT NULL,
  `officer_salary` decimal(10,2) DEFAULT NULL,
  `officer_contact` varchar(50) DEFAULT NULL,
  `officer_station_name` varchar(100) DEFAULT NULL,
  `officer_station_address` varchar(255) DEFAULT NULL,
  `victim_id` int DEFAULT NULL,
  `victim_name` varchar(100) DEFAULT NULL,
  `victim_age` int DEFAULT NULL,
  `victim_gender` varchar(10) DEFAULT NULL,
  `victim_address` varchar(255) DEFAULT NULL,
  `victim_city` varchar(50) DEFAULT NULL,
  `victim_state` varchar(50) DEFAULT NULL,
  `report_id` int DEFAULT NULL,
  `report_description` text,
  `report_date` date DEFAULT NULL,
  `station_id` int DEFAULT NULL,
  `station_name` varchar(100) DEFAULT NULL,
  `station_address` varchar(255) DEFAULT NULL,
  `station_city` varchar(50) DEFAULT NULL,
  `station_phone` varchar(20) DEFAULT NULL,
  `created_timestamp` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`record_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `crime_database_unnormalized`
--

LOCK TABLES `crime_database_unnormalized` WRITE;
/*!40000 ALTER TABLE `crime_database_unnormalized` DISABLE KEYS */;
INSERT INTO `crime_database_unnormalized` VALUES (1,1,'Chain Snatching','High','IPC 392','2024-01-15','Connaught Place','Central Delhi','Delhi','Delhi','Gold chain snatched from pedestrian',1,'Rajesh Kumar',34,'Male','123 Gandhi Nagar, Delhi','Delhi','Delhi',1,1,'2024-01-15','Connaught Place, Delhi',101,'Constable Ramesh Chandra','Police Constable',1,25000.00,'ramesh.chandra@delhipolice.gov.in','Connaught Place Police Station','CP Metro Station, New Delhi - 110001',201,'Sushma Devi',35,'Female','45 Rajouri Garden, Delhi','Delhi','Delhi',1,'Gold chain worth ₹25,000 snatched by bike-borne miscreant','2024-01-15',1,'Connaught Place Police Station','CP Metro Station, New Delhi - 110001','Delhi','011-23456789','2025-10-23 05:47:47'),(3,2,'Eve Teasing','Medium','IPC 509','2024-01-18','Brigade Road','MG Road Area','Bangalore','Karnataka','Harassment of woman at bus stop',2,'Priya Sharma',28,'Female','456 MG Road, Bangalore','Bangalore','Karnataka',1,2,'2024-01-18','Brigade Road, Bangalore',102,'SI Priyanka Nair','Sub Inspector',4,45000.00,'priyanka.nair@ksp.gov.in','Whitefield Police Station','ITPL Main Road, Bangalore - 560066',202,'Kavitha Menon',24,'Female','12 Koramangala, Bangalore','Bangalore','Karnataka',2,'Woman harassed and followed by unknown person','2024-01-18',2,'Whitefield Police Station','ITPL Main Road, Bangalore - 560066','Bangalore','080-12345678','2025-10-23 05:53:28'),(4,3,'House Breaking','High','IPC 454','2024-01-22','Salt Lake City','Salt Lake Area','Kolkata','West Bengal','Breaking into flat during daytime',3,'Amit Singh',42,'Male','789 Park Street, Kolkata','Kolkata','West Bengal',1,3,'2024-01-23','Salt Lake City, Kolkata',103,'Inspector Arjun Das','Inspector',5,60000.00,'arjun.das@kolkatapolice.gov.in','Park Street Police Station','1 Park Street, Kolkata - 700016',203,'Bidhan Sarkar',58,'Male','67 Ballygunge, Kolkata','Kolkata','West Bengal',3,'Jewelry worth ₹1,50,000 stolen from locked house','2024-01-22',3,'Park Street Police Station','1 Park Street, Kolkata - 700016','Kolkata','033-22334455','2025-10-23 05:53:28'),(5,4,'Dowry Harassment','Critical','IPC 498A','2024-01-25','Kothrud','FC Road Area','Pune','Maharashtra','Harassment for additional dowry',4,'Sunita Patel',31,'Female','321 FC Road, Pune','Pune','Maharashtra',1,4,'2024-01-26','Kothrud, Pune',104,'ASI Madhuri Desai','Assistant Sub Inspector',3,35000.00,'madhuri.desai@punecitypolice.gov.in','Deccan Gymkhana Police Station','FC Road, Pune - 411004',204,'Rohit Patil',29,'Male','89 Aundh, Pune','Pune','Maharashtra',4,'Victim threatened for bringing ₹2 lakh more dowry','2024-01-25',4,'Deccan Gymkhana Police Station','FC Road, Pune - 411004','Pune','020-25553344','2025-10-23 05:53:28'),(6,5,'Ganja Possession','Medium','NDPS Act 20','2024-02-02','Worli','Marine Drive Area','Mumbai','Maharashtra','Possession of 50 grams cannabis',5,'Ravi Gupta',39,'Male','654 Marine Drive, Mumbai','Mumbai','Maharashtra',1,5,'2024-02-02','Worli Naka, Mumbai',105,'DCP Rajesh Tiwari','Deputy Commissioner',8,120000.00,'rajesh.tiwari@mumbaipolice.gov.in','Marine Drive Police Station','Nariman Point, Mumbai - 400021',205,'Traffic Police',NULL,NULL,'Worli Naka, Mumbai','Mumbai','Maharashtra',5,'Ganja seized during vehicle checking at toll plaza','2024-02-02',5,'Marine Drive Police Station','Nariman Point, Mumbai - 400021','Mumbai','022-22667788','2025-10-23 05:53:28'),(7,6,'ATM Fraud','High','IPC 420','2024-02-08','Jubilee Hills','Banjara Hills Area','Hyderabad','Telangana','Skimming device found on ATM',6,'Kavya Reddy',26,'Female','987 Banjara Hills, Hyderabad','Hyderabad','Telangana',1,6,'2024-02-09','Jubilee Hills, Hyderabad',106,'SI Lakshmi Devi','Sub Inspector',4,45000.00,'lakshmi.devi@cyberabadpolice.gov.in','Jubilee Hills Police Station','Road No 36, Hyderabad - 500033',206,'Srinivas Reddy',42,'Male','34 Kondapur, Hyderabad','Hyderabad','Telangana',6,'₹75,000 fraudulently withdrawn using skimmed card data','2024-02-08',6,'Jubilee Hills Police Station','Road No 36, Hyderabad - 500033','Hyderabad','040-23344556','2025-10-23 05:53:28');
/*!40000 ALTER TABLE `crime_database_unnormalized` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `crime_report`
--

DROP TABLE IF EXISTS `crime_report`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `crime_report` (
  `report_id` int NOT NULL,
  `crime_id` int NOT NULL,
  `victim_id` int NOT NULL,
  `descript` text NOT NULL,
  `D_O_C` date NOT NULL,
  PRIMARY KEY (`report_id`),
  KEY `crime_id` (`crime_id`),
  KEY `victim_id` (`victim_id`),
  CONSTRAINT `crime_report_ibfk_1` FOREIGN KEY (`crime_id`) REFERENCES `crime` (`crime_id`),
  CONSTRAINT `crime_report_ibfk_2` FOREIGN KEY (`victim_id`) REFERENCES `victim` (`victim_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `crime_report`
--

LOCK TABLES `crime_report` WRITE;
/*!40000 ALTER TABLE `crime_report` DISABLE KEYS */;
INSERT INTO `crime_report` VALUES (2,2,202,'Woman harassed and followed by unknown person','2024-01-18'),(3,3,203,'Jewelry worth ₹1,50,000 stolen from locked house','2024-01-22'),(4,4,204,'Victim threatened for bringing ₹2 lakh more dowry','2024-01-25'),(5,5,205,'Ganja seized during vehicle checking at toll plaza','2024-02-02'),(6,6,206,'₹75,000 fraudulently withdrawn using skimmed card data','2024-02-08'),(7,7,207,'Wife beaten by husband for talking to neighbors','2024-02-12'),(8,8,208,'Driver arrested with blood alcohol level above legal limit','2024-02-15'),(9,9,209,'iPhone 14 worth ₹80,000 snatched from passenger','2024-02-20'),(10,10,210,'₹50,000 transferred through fake payment requests','2024-02-25'),(11,11,211,'Car parked blocking traffic lane during peak hours','2024-03-01'),(12,12,212,'Stone pelting incident injuring 5 people','2024-03-05');
/*!40000 ALTER TABLE `crime_report` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_log_report_deletion` BEFORE DELETE ON `crime_report` FOR EACH ROW BEGIN
    INSERT INTO audit_log (action_type, table_name, record_id, details)
    VALUES ('DELETE', 'crime_report', OLD.report_id, 
            CONCAT('Report deleted: Crime ID ', OLD.crime_id, ', Victim ID ', OLD.victim_id));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `criminal`
--

DROP TABLE IF EXISTS `criminal`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `criminal` (
  `criminal_id` int NOT NULL,
  `criminal_name` varchar(100) NOT NULL,
  `age` int NOT NULL,
  `gender` varchar(10) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`criminal_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `criminal`
--

LOCK TABLES `criminal` WRITE;
/*!40000 ALTER TABLE `criminal` DISABLE KEYS */;
INSERT INTO `criminal` VALUES (1,'Rajesh Kumar',34,'Male','123 Gandhi Nagar, Delhi'),(2,'Priya Sharma',28,'Female','456 MG Road, Bangalore'),(3,'Amit Singh',42,'Male','789 Park Street, Kolkata'),(4,'Sunita Patel',31,'Female','321 FC Road, Pune'),(5,'Ravi Gupta',39,'Male','654 Marine Drive, Mumbai'),(6,'Kavya Reddy',26,'Female','987 Banjara Hills, Hyderabad'),(7,'Deepak Yadav',45,'Male','147 Civil Lines, Jaipur'),(8,'Meera Joshi',33,'Female','258 Sector 17, Chandigarh'),(9,'Vikram Malhotra',29,'Male','369 Anna Salai, Chennai'),(10,'Neha Agarwal',37,'Female','741 Linking Road, Mumbai'),(11,'Suresh Mishra',41,'Male','852 Hazratganj, Lucknow'),(12,'Anjali Das',24,'Female','Banaras'),(13,'Ankit Ghosh',20,'male','Baruipada');
/*!40000 ALTER TABLE `criminal` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `location`
--

DROP TABLE IF EXISTS `location`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `location` (
  `location_id` int NOT NULL AUTO_INCREMENT,
  `street_address` varchar(255) DEFAULT NULL,
  `area` varchar(100) DEFAULT NULL,
  `city` varchar(50) NOT NULL,
  `state` varchar(50) NOT NULL,
  `pincode` varchar(10) DEFAULT NULL,
  `country` varchar(50) DEFAULT 'India',
  `created_date` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`location_id`)
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `location`
--

LOCK TABLES `location` WRITE;
/*!40000 ALTER TABLE `location` DISABLE KEYS */;
INSERT INTO `location` VALUES (1,'123 Gandhi Nagar','123 Gandhi Nagar','Delhi','Delhi',NULL,'India','2025-10-23 17:29:52'),(2,'456 MG Road','456 MG Road','Bangalore','Karnataka',NULL,'India','2025-10-23 17:29:52'),(3,'789 Park Street','789 Park Street','Kolkata','West Bengal',NULL,'India','2025-10-23 17:29:52'),(4,'321 FC Road','321 FC Road','Pune','Maharashtra',NULL,'India','2025-10-23 17:29:52'),(5,'654 Marine Drive','654 Marine Drive','Mumbai','Maharashtra',NULL,'India','2025-10-23 17:29:52'),(6,'987 Banjara Hills','987 Banjara Hills','Hyderabad','Telangana',NULL,'India','2025-10-23 17:29:52'),(7,'147 Civil Lines','147 Civil Lines','Jaipur','Rajasthan',NULL,'India','2025-10-23 17:29:52'),(8,'258 Sector 17','258 Sector 17','Chandigarh','Chandigarh',NULL,'India','2025-10-23 17:29:52'),(9,'369 Anna Salai','369 Anna Salai','Chennai','Tamil Nadu',NULL,'India','2025-10-23 17:29:52'),(10,'741 Linking Road','741 Linking Road','Mumbai','Maharashtra',NULL,'India','2025-10-23 17:29:52'),(11,'852 Hazratganj','852 Hazratganj','Lucknow','Uttar Pradesh',NULL,'India','2025-10-23 17:29:52'),(12,'Banaras','Banaras','Banaras','Unknown',NULL,'India','2025-10-23 17:29:52'),(13,'45 Rajouri Garden','45 Rajouri Garden','Delhi','Delhi',NULL,'India','2025-10-23 17:29:52'),(14,'12 Koramangala','12 Koramangala','Bangalore','Karnataka',NULL,'India','2025-10-23 17:29:52'),(15,'67 Ballygunge','67 Ballygunge','Kolkata','West Bengal',NULL,'India','2025-10-23 17:29:52'),(16,'89 Aundh','89 Aundh','Pune','Maharashtra',NULL,'India','2025-10-23 17:29:52'),(17,'Worli Naka','Worli Naka','Mumbai','Maharashtra',NULL,'India','2025-10-23 17:29:52'),(18,'34 Kondapur','34 Kondapur','Hyderabad','Telangana',NULL,'India','2025-10-23 17:29:52'),(19,'56 Vaishali Nagar','56 Vaishali Nagar','Jaipur','Unknown',NULL,'India','2025-10-23 17:29:52'),(20,'Outer Ring Road','Outer Ring Road','Bangalore','Karnataka',NULL,'India','2025-10-23 17:29:52'),(21,'78 Mylapore','78 Mylapore','Chennai','Tamil Nadu',NULL,'India','2025-10-23 17:29:52'),(22,'23 Hitech City','23 Hitech City','Hyderabad','Telangana',NULL,'India','2025-10-23 17:29:52'),(23,'Kakkan Street','Potheri','Chennai','Tamil Nadu','603203','India','2025-11-01 18:30:00');
/*!40000 ALTER TABLE `location` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `officer`
--

DROP TABLE IF EXISTS `officer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `officer` (
  `officer_id` int NOT NULL,
  `officer_name` varchar(100) NOT NULL,
  `officer_rank` varchar(50) DEFAULT NULL,
  `contact` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`officer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `officer`
--

LOCK TABLES `officer` WRITE;
/*!40000 ALTER TABLE `officer` DISABLE KEYS */;
INSERT INTO `officer` VALUES (101,'Constable Ramesh Chandra','Police Constable','873954832'),(102,'SI Priyanka Nair','Sub Inspector','5645645744'),(103,'Inspector Arjun Das','Inspector','23526425747'),(104,'ASI Madhuri Desai','Assistant Sub Inspector','43455865'),(105,'DCP Rajesh Tiwari','Deputy Commissioner','3243543265'),(106,'SI Lakshmi Devi','Sub Inspector','435635654'),(107,'Inspector Mohan Singh','Inspector','543623453'),(108,'Constable Geeta Kumari','Police Constable','354645575675'),(109,'SI Karthik Raj','Sub Inspector','43523434222'),(110,'Inspector Swati Jain','Inspector','45645645654'),(111,'ACP Vinod Kumar','Assistant Commissioner','3235353454'),(112,'Constable Ritu Sharma','Police Constable','4356546546');
/*!40000 ALTER TABLE `officer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `officer_station`
--

DROP TABLE IF EXISTS `officer_station`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `officer_station` (
  `assignment_id` int NOT NULL AUTO_INCREMENT,
  `officer_id` int NOT NULL,
  `station_id` int NOT NULL,
  `assignment_date` date NOT NULL,
  `end_date` date DEFAULT NULL,
  `is_current` tinyint(1) DEFAULT '1',
  `role` varchar(50) DEFAULT NULL,
  `created_date` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`assignment_id`),
  KEY `officer_id` (`officer_id`),
  KEY `station_id` (`station_id`),
  CONSTRAINT `officer_station_ibfk_1` FOREIGN KEY (`officer_id`) REFERENCES `officer` (`officer_id`),
  CONSTRAINT `officer_station_ibfk_2` FOREIGN KEY (`station_id`) REFERENCES `station` (`station_id`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `officer_station`
--

LOCK TABLES `officer_station` WRITE;
/*!40000 ALTER TABLE `officer_station` DISABLE KEYS */;
INSERT INTO `officer_station` VALUES (1,101,1,'2022-01-15',NULL,1,'Patrol Officer','2025-10-23 17:36:06'),(2,102,2,'2021-06-01',NULL,1,'Station In-charge','2025-10-23 17:36:06'),(3,103,3,'2020-03-20',NULL,1,'Investigation Officer','2025-10-23 17:36:06'),(4,104,4,'2023-02-10',NULL,1,'Duty Officer','2025-10-23 17:36:06'),(5,105,5,'2019-08-15',NULL,1,'Zone Commander','2025-10-23 17:36:06'),(6,106,6,'2022-11-01',NULL,1,'Cyber Crime Officer','2025-10-23 17:36:06'),(7,107,7,'2021-04-05',NULL,1,'Station In-charge','2025-10-23 17:36:06'),(8,108,8,'2023-01-20',NULL,1,'Traffic Coordinator','2025-10-23 17:36:06'),(9,109,9,'2020-09-12',NULL,1,'Crime Prevention Officer','2025-10-23 17:36:06'),(10,110,10,'2022-07-18',NULL,1,'Investigation Head','2025-10-23 17:36:06'),(11,111,1,'2018-05-10',NULL,1,'Senior Inspector','2025-10-23 17:36:06'),(12,112,2,'2023-03-25',NULL,1,'Beat Officer','2025-10-23 17:36:06'),(13,101,5,'2020-01-01','2021-12-31',0,'Junior Constable','2025-10-23 17:36:06'),(14,105,1,'2015-06-15','2019-08-14',0,'Assistant Commissioner','2025-10-23 17:36:06'),(15,103,10,'2018-02-20','2020-03-19',0,'Detective','2025-10-23 17:36:06');
/*!40000 ALTER TABLE `officer_station` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `station`
--

DROP TABLE IF EXISTS `station`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `station` (
  `station_id` int NOT NULL,
  `station_name` varchar(100) NOT NULL,
  `location` varchar(255) NOT NULL,
  PRIMARY KEY (`station_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `station`
--

LOCK TABLES `station` WRITE;
/*!40000 ALTER TABLE `station` DISABLE KEYS */;
INSERT INTO `station` VALUES (1,'Connaught Place Police Station','CP Metro Station, New Delhi - 110001'),(2,'Whitefield Police Station','ITPL Main Road, Bangalore - 560066'),(3,'Park Street Police Station','1 Park Street, Kolkata - 700016'),(4,'Deccan Gymkhana Police Station','FC Road, Pune - 411004'),(5,'Marine Drive Police Station','Nariman Point, Mumbai - 400021'),(6,'Jubilee Hills Police Station','Road No 36, Hyderabad - 500033'),(7,'Civil Lines Police Station','Station Road, Jaipur - 302006'),(8,'Sector 17 Police Station','UT Secretariat, Chandigarh - 160017'),(9,'T Nagar Police Station','Pondy Bazaar, Chennai - 600017'),(10,'Crime Branch Mumbai','Crawford Market, Mumbai - 400001');
/*!40000 ALTER TABLE `station` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `v_crime_hotspots`
--

DROP TABLE IF EXISTS `v_crime_hotspots`;
/*!50001 DROP VIEW IF EXISTS `v_crime_hotspots`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_crime_hotspots` AS SELECT 
 1 AS `location`,
 1 AS `total_crimes`,
 1 AS `crime_varieties`,
 1 AS `crime_types`,
 1 AS `most_recent_crime`,
 1 AS `avg_days_old`,
 1 AS `priority_level`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_crime_statistics`
--

DROP TABLE IF EXISTS `v_crime_statistics`;
/*!50001 DROP VIEW IF EXISTS `v_crime_statistics`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_crime_statistics` AS SELECT 
 1 AS `total_crimes`,
 1 AS `total_arrests`,
 1 AS `unique_criminals`,
 1 AS `total_victims`,
 1 AS `clearance_rate`,
 1 AS `avg_resolution_days`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_officer_performance`
--

DROP TABLE IF EXISTS `v_officer_performance`;
/*!50001 DROP VIEW IF EXISTS `v_officer_performance`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_officer_performance` AS SELECT 
 1 AS `officer_id`,
 1 AS `officer_name`,
 1 AS `officer_rank`,
 1 AS `arrests_made`,
 1 AS `crimes_solved`,
 1 AS `avg_resolution_days`,
 1 AS `last_arrest_date`,
 1 AS `first_arrest_date`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_serial_criminals`
--

DROP TABLE IF EXISTS `v_serial_criminals`;
/*!50001 DROP VIEW IF EXISTS `v_serial_criminals`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_serial_criminals` AS SELECT 
 1 AS `criminal_id`,
 1 AS `criminal_name`,
 1 AS `age`,
 1 AS `gender`,
 1 AS `address`,
 1 AS `arrest_count`,
 1 AS `crimes_committed`,
 1 AS `last_arrest_date`,
 1 AS `days_since_last_arrest`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `victim`
--

DROP TABLE IF EXISTS `victim`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `victim` (
  `victim_id` int NOT NULL,
  `victim_name` varchar(100) NOT NULL,
  `age` int DEFAULT NULL,
  `gender` varchar(10) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`victim_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `victim`
--

LOCK TABLES `victim` WRITE;
/*!40000 ALTER TABLE `victim` DISABLE KEYS */;
INSERT INTO `victim` VALUES (201,'Sushma Devi',35,'Female','45 Rajouri Garden, Delhi'),(202,'Kavitha Menon',24,'Female','12 Koramangala, Bangalore'),(203,'Bidhan Sarkar',58,'Male','67 Ballygunge, Kolkata'),(204,'Rohit Patil',29,'Male','89 Aundh, Pune'),(205,'Traffic Police',46,'None','Worli Naka, Mumbai'),(206,'Srinivas Reddy',42,'Male','34 Kondapur, Hyderabad'),(207,'Sunita Sharma',31,'Female','56 Vaishali Nagar, Jaipur'),(208,'Traffic Dept',34,'None','Outer Ring Road, Bangalore'),(209,'Murugan Pillai',48,'Male','78 Mylapore, Chennai'),(210,'Dr. Anita Agrawal',39,'Female','23 Hitech City, Hyderabad'),(211,'Traffic Warden',35,'Male','Central Delhi Traffic Office'),(212,'Ravi Gupta',44,'Male','90 Shivaji Nagar, Mumbai');
/*!40000 ALTER TABLE `victim` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Final view structure for view `v_crime_hotspots`
--

/*!50001 DROP VIEW IF EXISTS `v_crime_hotspots`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_crime_hotspots` AS select `c`.`location` AS `location`,count(0) AS `total_crimes`,count(distinct `c`.`crime_type`) AS `crime_varieties`,group_concat(distinct `c`.`crime_type` separator ', ') AS `crime_types`,max(`c`.`D_O_C`) AS `most_recent_crime`,round(avg((to_days('2024-10-14') - to_days(`c`.`D_O_C`))),0) AS `avg_days_old`,(case when (count(0) >= 3) then 'HIGH PRIORITY' when (count(0) = 2) then 'MEDIUM PRIORITY' else 'LOW PRIORITY' end) AS `priority_level` from `crime` `c` group by `c`.`location` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_crime_statistics`
--

/*!50001 DROP VIEW IF EXISTS `v_crime_statistics`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_crime_statistics` AS select count(distinct `c`.`crime_id`) AS `total_crimes`,count(distinct `ar`.`arrest_id`) AS `total_arrests`,count(distinct `cr`.`criminal_id`) AS `unique_criminals`,count(distinct `v`.`victim_id`) AS `total_victims`,round(((count(distinct `ar`.`arrest_id`) / count(distinct `c`.`crime_id`)) * 100),2) AS `clearance_rate`,round(avg((to_days(`ar`.`arrest_date`) - to_days(`c`.`D_O_C`))),1) AS `avg_resolution_days` from ((((`crime` `c` left join `arrest` `ar` on((`c`.`crime_id` = `ar`.`crime_id`))) left join `criminal` `cr` on((`ar`.`criminal_id` = `cr`.`criminal_id`))) left join `crime_report` `crp` on((`c`.`crime_id` = `crp`.`crime_id`))) left join `victim` `v` on((`crp`.`victim_id` = `v`.`victim_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_officer_performance`
--

/*!50001 DROP VIEW IF EXISTS `v_officer_performance`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_officer_performance` AS select `o`.`officer_id` AS `officer_id`,`o`.`officer_name` AS `officer_name`,`o`.`officer_rank` AS `officer_rank`,count(distinct `ar`.`arrest_id`) AS `arrests_made`,count(distinct `ar`.`crime_id`) AS `crimes_solved`,round(avg((to_days(`ar`.`arrest_date`) - to_days(`c`.`D_O_C`))),1) AS `avg_resolution_days`,max(`ar`.`arrest_date`) AS `last_arrest_date`,min(`ar`.`arrest_date`) AS `first_arrest_date` from ((`officer` `o` left join `arrest` `ar` on((`o`.`officer_id` = `ar`.`officer_id`))) left join `crime` `c` on((`ar`.`crime_id` = `c`.`crime_id`))) group by `o`.`officer_id`,`o`.`officer_name`,`o`.`officer_rank` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_serial_criminals`
--

/*!50001 DROP VIEW IF EXISTS `v_serial_criminals`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_serial_criminals` AS select `cr`.`criminal_id` AS `criminal_id`,`cr`.`criminal_name` AS `criminal_name`,`cr`.`age` AS `age`,`cr`.`gender` AS `gender`,`cr`.`address` AS `address`,count(`ar`.`arrest_id`) AS `arrest_count`,group_concat(distinct `c`.`crime_type` separator ', ') AS `crimes_committed`,max(`ar`.`arrest_date`) AS `last_arrest_date`,(to_days('2024-10-14') - to_days(max(`ar`.`arrest_date`))) AS `days_since_last_arrest` from ((`criminal` `cr` left join `arrest` `ar` on((`cr`.`criminal_id` = `ar`.`criminal_id`))) left join `crime` `c` on((`ar`.`crime_id` = `c`.`crime_id`))) group by `cr`.`criminal_id`,`cr`.`criminal_name`,`cr`.`age`,`cr`.`gender`,`cr`.`address` having (`arrest_count` > 0) order by `arrest_count` desc */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-11-02 19:50:21

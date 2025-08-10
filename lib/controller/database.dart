import 'dart:convert';

import 'package:postgres/postgres.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:typed_data';

class Database {
  final DatabaseService _dbService = DatabaseService();
  
  Future<List<Map<String, dynamic>>> loginCheck(String email, String password) async {
    List<Map<String, dynamic>> userLogin = [];
    try {
      await _dbService.initializeConnection();
      await _dbService.getConnection();
      List results = await _dbService.connection.query(
        '''SELECT userid,user_image FROM public.tbluser WHERE email = @email AND password = @password''',
        substitutionValues: {
          'email': email,
          'password': password,
        },
      );
      for (var row in results) {
        userLogin.add({
          'userid': row[0].toString(),
          'user_image': row[1] != null ? row[1] as Uint8List : null,
        });
      }
      await _dbService.connection.close();
      return userLogin;
    } catch (e) {
      throw Exception('Database connection or query failed: $e');
    } finally {
      await _dbService.connection.close();
    }
  }

  Future<List<Map<String, dynamic>>> loginCheckSAdmin(String email, String password) async {
    List<Map<String, dynamic>> userLogin = [];
    try {
      await _dbService.initializeConnection();
      await _dbService.getConnection();
      List results = await _dbService.connection.query(
        '''
        SELECT tbluser.userid,tblshelter.shelterid FROM tbluser
          JOIN tblshelter
          ON tbluser.userid = tblshelter.shelter_userid
          WHERE tbluser.email = @email AND tbluser.password = @password
          AND tblshelter.applystatus = 1
        ''',
        substitutionValues: {
          'email': email,
          'password': password,
        },
      );
      for (var row in results) {
        userLogin.add({
          'userid': row[0].toString(),
          'shelterid': row[1].toString(),
        });
      }
      await _dbService.connection.close();
      return userLogin;
    } catch (e) {
      throw Exception('Database connection or query failed: $e');
    } finally {
      await _dbService.connection.close();
    }
  }

  Future<List<Map<String, dynamic>>> loginCheckGoogle(String email) async {
    List<Map<String, dynamic>> userLogin = [];
    try {
      await _dbService.initializeConnection();
      await _dbService.getConnection();
      List results = await _dbService.connection.query(
        '''SELECT userid,user_image FROM public.tbluser WHERE email = @email''',
        substitutionValues: {
          'email': email,
        },
      );
      for (var row in results) {
        userLogin.add({
          'userid': row[0].toString(),
        });
      }
      await _dbService.connection.close();
      return userLogin;
    } catch (e) {
      throw Exception('Database connection or query failed: $e');
    } finally {
      await _dbService.connection.close();
    }
  }

  Future<List<Map<String, dynamic>>> loginCheckSAdminGoogle(String email) async {
    List<Map<String, dynamic>> userLogin = [];
    try {
      await _dbService.initializeConnection();
      await _dbService.getConnection();
      List results = await _dbService.connection.query(
        '''
        SELECT tbluser.userid,tblshelter.shelterid FROM tbluser
          JOIN tblshelter
          ON tbluser.userid = tblshelter.shelter_userid
          WHERE tbluser.email = @email
          AND tblshelter.applystatus = 1
        ''',
        substitutionValues: {
          'email': email,
        },
      );
      for (var row in results) {
        userLogin.add({
          'userid': row[0].toString(),
          'shelterid': row[1].toString(),
        });
      }
      await _dbService.connection.close();
      return userLogin;
    } catch (e) {
      throw Exception('Database connection or query failed: $e');
    } finally {
      await _dbService.connection.close();
    }
  }

  Future<List<Map<String, dynamic>>> getCategoryFromAWS() async {
    List<Map<String, dynamic>> category = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();
    List results = await _dbService.connection.query(
      '''SELECT * FROM tblcategory''',
    );

    for (var row in results) {
      category.add({
        'category_id': row[0].toString(),
        'category_name': row[1].toString(),
        'category_image': row[2] as Uint8List,
      });
    }
    await _dbService.connection.close();
    return category;
  }

  Future<List<Map<String, dynamic>>> getSubcategoryFromAWS() async {
    List<Map<String, dynamic>> category = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();
    List results = await _dbService.connection.query(
      '''SELECT * FROM tblsubcategory''',
    );

    for (var row in results) {
      category.add({
        'subcategoryid': row[0].toString(),
        'subcategory_name': row[1].toString(),
      });
    }
    await _dbService.connection.close();
    return category;
  }

  Future<List<Map<String, dynamic>>> getDisasterLocationFromAWS(double latitude,double longitude) async {
    List<Map<String, dynamic>> disasterLocationDetails = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();

    List results = await _dbService.connection.query(
      '''
        SELECT 
          tblReport.report_subcategoryid,
          COUNT(tblReport.report_subcategoryid) AS reportCount,
          AVG(tblReport.latitude) AS avg_latitude,
          AVG(tblReport.longitude) AS avg_longitude,
          TO_CHAR(MIN(tblReport.report_datetime), 'DD-MM-YYYY HH24:MI:SS') AS first_report_datetime,
          AVG(tblReport.severity) AS avg_severity,
          tblcategory.category_image,
          tblcategory.category_name,
          tblsubcategory.subcategory_name,
          (6371 * acos(cos(radians(@latitude)) * cos(radians(AVG(tblReport.latitude))) 
            * cos(radians(AVG(tblReport.longitude)) - radians(@longitude)) + sin(radians(@latitude))
            * sin(radians(AVG(tblReport.latitude)))))
          AS distance
        FROM tblReport
        JOIN tblsubcategory ON tblReport.report_subcategoryid = tblsubcategory.subcategoryid
        JOIN tblcategory ON tblcategory.categoryid = tblsubcategory.category_id
        WHERE tblReport.isActive = 1
        GROUP BY 
          tblReport.report_subcategoryid,
          ROUND(tblReport.latitude),
          ROUND(tblReport.longitude),
          tblcategory.category_image,
          tblcategory.category_name,
          tblsubcategory.subcategory_name
        HAVING 
          COUNT(*) > 1;
      ''',
        substitutionValues: {
          'latitude': latitude,
          'longitude': longitude
        }
    );

    for (var row in results) {
      disasterLocationDetails.add({
        'report_subcategoryId': row[0].toString(),
        'reportcount': row[1].toString(),
        'latitude': row[2],
        'longitude': row[3],
        'firstReport': row[4].toString(),
        'severity': row[5].toString(),
        'category_image': row[6] != null ? row[6] as Uint8List : null,
        'category_name': row[7].toString(),
        'subcategory_name': row[8].toString(),
        'distance': row[9].toString(),
      });
    }

    await _dbService.connection.close();
    return disasterLocationDetails;
  }

  Future<List<Map<String, dynamic>>> getSubCategoryFromAWS(String categoryId) async {
    List<Map<String, dynamic>> subcategory = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();
    List results = await _dbService.connection.query(
        '''SELECT subc.subcategoryid,subc.subcategory_name,c.categoryid FROM tblsubcategory subc
         FULL OUTER JOIN tblcategory c ON subc.category_id = c.categoryid
         WHERE c.categoryid = @categoryId''',
        substitutionValues: {'categoryId': categoryId});

    for (var row in results) {
      subcategory.add({
        'subcategoryid': row[0].toString(),
        'subcategory_name': row[1].toString(),
        'category_name': row[2].toString()
      });
    }
    await _dbService.connection.close();
    return subcategory;
  }

  Future<List<Map<String, dynamic>>> getProfileFromAWS(String userId) async {
    List<Map<String, dynamic>> userProfile = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();
    List results = await _dbService.connection
        .query('''SELECT fname,lname,email,user_image FROM public.tbluser
         WHERE userid = @userid''', substitutionValues: {'userid': userId});

    for (var row in results) {
      userProfile.add({
        'fname': row[0].toString(),
        'lname': row[1].toString(),
        'email': row[2].toString(),
        'user_image': row[3] != null ? row[3] as Uint8List : null,
      });
    }
    await _dbService.closeConnection();
    return userProfile;
  }

  Future<List<Map<String, dynamic>>> getNewsFromAWS() async {
    List<Map<String, dynamic>> news = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();
    List results = await _dbService.connection.query(
        '''
        SELECT 
          tblnews.newsid,
          tblnews.newstitle,
          TO_CHAR(tblnews.newsdate, 'DD Month YYYY'),
          tblnews.news_image,
          tblnews.description,
          tblnews.severity,
          tblsubcategory.subcategory_name 
        FROM tblnews
        JOIN tblsubcategory on tblnews.news_subcategoryid = tblsubcategory.subcategoryid
        WHERE isannouncement = 0
        AND tblnews.newsdate >= CURRENT_DATE - INTERVAL '3 days'
        ORDER BY tblnews.newsdate DESC;
        ''');

    for (var row in results) {
      news.add({
        'newsid': row[0].toString(),
        'newstitle': row[1].toString(),
        'newsdate': row[2].toString(),
        'news_image': row[3] != null ? row[3] as Uint8List : null,
        'description': row[4].toString(),
        'severity': row[5],
        'subcategory_name': row[6].toString(),
      });
    }

    await _dbService.closeConnection();
    return news;
  }

  Future<List<Map<String, dynamic>>> getAnnouncementFromAWS() async {List<Map<String, dynamic>> announcement = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();
    List results = await _dbService.connection.query('''SELECT news_image
            FROM tblnews
            WHERE isannouncement = 1
            ORDER BY tblnews.newsdate DESC;''');

    for (var row in results) {
      announcement
          .add({'news_image': row[0] != null ? row[0] as Uint8List : null});
    }
    await _dbService.closeConnection();
    return announcement;
  }

  Future<List<Map<String, dynamic>>> getShelterLocation(double latitude, double longitude) async {
    List<Map<String, dynamic>> shelterLocation = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();
    List results = await _dbService.connection.query('''
        SELECT 
            tbls.*,
            tbluser.phone,
            (6371 * acos(cos(radians(@latitude)) * cos(radians(latitude)) 
            * cos(radians(longitude) - radians(@longitude)) + sin(radians(@latitude))
            * sin(radians(latitude)))) AS distance
          FROM tblshelter tbls
          JOIN tbluser
          ON tbls.shelter_userid = tbluser.userid
          WHERE tbls.applystatus = @applystatus
        ''', substitutionValues: {
      'applystatus': 1,
      'longitude': longitude,
      'latitude': latitude,
    });

    for (var row in results) {
      shelterLocation.add({
        'shelterid': row[0].toString(),
        'shelter_name': row[1].toString(),
        'shelter_capacity': row[2],
        'address': row[3].toString(),
        'latitude': row[7],
        'longitude': row[8],
        'ison': row[9].toString(),
        'shelter_image': row[12] != null ? row[12] as Uint8List : null,
        'phone': row[13].toString(),
        'distance': row[14],
      });
    }
    await _dbService.closeConnection();
    return shelterLocation;
  }

  Future<List<Map<String, dynamic>>> getShelterFromAWS(String? condition, String latitude, String longitude) async {
    List<Map<String, dynamic>> shelter = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();
    String baseQuery = '''
      SELECT *
      FROM (
          SELECT 
              tblshelter.shelter_name, 
              tblshelter.shelter_capacity,
              tblshelter.shelter_image, 
              tblshelter.latitude, 
              tblshelter.longitude,
              (6371 * acos(cos(radians(@latitude)) * cos(radians(latitude)) 
                * cos(radians(longitude) - radians(@longitude)) + sin(radians(@latitude))
                * sin(radians(latitude)))) AS distance,
              tblshelter.ison,
              tblshelter.applystatus
          FROM tblshelter
      ) AS shelters
      ''';

    String conditionClause = (condition != null && condition.isNotEmpty)
        ? condition
        : "WHERE applystatus = 1";
    String fullQuery = '$baseQuery $conditionClause ORDER BY distance';

    List results = await _dbService.connection.query(fullQuery, substitutionValues: {
      'latitude': latitude,
      'longitude': longitude,
    });

    for (var row in results) {
      shelter.add({
        'shelter_name': row[0].toString(),
        'shelter_capacity': row[1].toString(),
        'shelter_image': row[2] != null ? row[2] as Uint8List : null,
        'distance': row[5].toString(),
        'ison': row[6].toString()
      });
    }
    await _dbService.closeConnection();
    return shelter;
  }

  Future<List<Map<String, dynamic>>> getItemCategoryFromAWS() async {
    List<Map<String, dynamic>> itemCategory = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();
    List results = await _dbService.connection
        .query('''
        Select DISTINCT item_name from tblshelter_item
        ''');

    for (var row in results) {
      itemCategory
          .add(
          {'item_name': row[0].toString(),
          });
    }
    await _dbService.closeConnection();
    return itemCategory;
  }

  Future<List<Map<String, dynamic>>> getShelterDonationFromAWS(String? conditionResult, String latitude, String longitude) async {
    List<Map<String, dynamic>> shelterDonation = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();
    String baseQuery = '''
      SELECT tblshelter.shelterid,tblshelter.shelter_name,tblshelter.latitude,tblshelter.longitude,
          (6371 * acos(cos(radians(@latitude)) * cos(radians(latitude)) 
          * cos(radians(longitude) - radians(@longitude)) + sin(radians(@latitude))
          * sin(radians(latitude)))) AS distance,
          tblshelter.shelter_image
        FROM tblshelter
        JOIN tblshelter_item 
        ON tblshelter.shelterid = tblshelter_item.item_shelterid
        WHERE tblshelter_item.isflagged = @isflagged AND tblshelter.ison = 1
      ''';

    String conditionClause = conditionResult ?? ' ';
    String fullQuery = '$baseQuery $conditionClause ORDER BY distance';

    List results = await _dbService.connection.query(fullQuery,
        substitutionValues: {
          'latitude': latitude,
          'longitude': longitude,
          'isflagged': 1
        });

    for (var row in results) {
      shelterDonation.add({
        'shelterid': row[0].toString(),
        'shelter_name': row[1].toString(),
        'distance': row[4].toString(),
        'shelter_image': row[5] != null ? row[5] as Uint8List : null,
      });
    }
    await _dbService.closeConnection();
    return shelterDonation;
  }

  Future<List<Map<String, dynamic>>> getShelterDonationFlaggedItemFromAWS(String shelterid) async {
    List<Map<String, dynamic>> shelterDonationFlaggedItem = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();
    List results = await _dbService.connection.query(
      '''
        SELECT 
          (
            SELECT 
                CASE 
                    WHEN COUNT(item_name) > 1 THEN STRING_AGG(item_name, ', ')
                    ELSE MAX(item_name)
                END
            FROM 
                tblshelter_item
            WHERE 
                item_shelterid = @shelterid
                AND isflagged = @isflagged
          )AS combined_item_names,
          item_name,
          item_image,
          item_price, 
          itemid,
          0 AS quantity
        from tblshelter_item
        WHERE item_shelterid = @shelterid
        AND isflagged = @isflagged
        ''',
      substitutionValues: {'shelterid': shelterid, 'isflagged': 1},
    );

    for (var row in results) {
      shelterDonationFlaggedItem.add({
        'combinedItem': row[0].toString(),
        'item_name': row[1].toString(),
        'item_image': row[2] != null ? row[2] as Uint8List : null,
        'item_price': row[3].toString(),
        'itemid': row[4].toString(),
        'quantity': row[5].toString(),
      });
    }
    await _dbService.closeConnection();
    return shelterDonationFlaggedItem;
  }

  Future<List<Map<String, dynamic>>> getUserVolunteering(String userloggedid) async {
    List<Map<String, dynamic>> userVolunteering = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();
    List results = await _dbService.connection.query(
      '''
      SELECT
        (Select tblshelter.shelter_name 
          FROM tblshelter 
          WHERE tblshelter.shelterid = tblShelter_Volunteer.volunteer_shelterid
        ),
        (Select tblshelter.shelter_image 
          FROM tblshelter 
          WHERE tblshelter.shelterid = tblShelter_Volunteer.volunteer_shelterid
        ),
        (SELECT task_name 
          FROM tblvolunteertask  
          WHERE tblvolunteertask.taskid = tblShelter_Volunteer.volunteer_taskid_applied
        )  AS TaskApplied,
        (SELECT task_name 
          FROM tblvolunteertask  
          WHERE tblvolunteertask.taskid = tblShelter_Volunteer.volunteer_taskid_get
        ) AS TaskAssigned,
        TO_CHAR(volunteer_date, 'DD-MM-YYYY') AS vdate,
        TO_CHAR(volunteer_time, 'HH24:MI:SS') AS vtime,
        volunteer_date,
        volunteer_time,
        status
      FROM tblShelter_Volunteer
      WHERE tblShelter_Volunteer.volunteer_userid = @userloggedid
    AND status = @status
    AND volunteer_date >= NOW()
    ''',
      substitutionValues: {
        'userloggedid': userloggedid,
        'status': 1,
      },
    );

    for (var row in results) {
      userVolunteering.add({
        'shelter_name': row[0].toString(),
        'shelter_image': row[1] != null ? row[1] as Uint8List : null,
        'TaskAssigned': row[3].toString(),
        'volunteer_date': '${row[5].toString()}${row[6].toString()}',
      });
    }
    await _dbService.closeConnection();
    return userVolunteering;
  }

  Future<List<Map<String, dynamic>>> getShelterItemFromAWS(String shelterId) async {
    List<Map<String, dynamic>> userVolunteering = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();
    List results = await _dbService.connection.query(
      '''
      SELECT *,
      COALESCE((
        SELECT SUM(tbldonation_item.quantity)
        FROM tbldonation
        JOIN tbldonation_item
        ON tbldonation.donationid = tbldonation_item.donationitem_donationid
        WHERE tbldonation.donation_shelterid = @shelterId
        AND tbldonation_item.isin = @isin
        AND tbldonation_item.donationitem_itemid = tblshelter_item.itemid
      ), 0) AS quantity,
      COALESCE((
        SELECT SUM(tbldonation_item.quantity)
        FROM tbldonation
        JOIN tbldonation_item
        ON tbldonation.donationid = tbldonation_item.donationitem_donationid
        WHERE tbldonation.donation_shelterid = @shelterId
        AND tbldonation_item.isin = @isin
        AND tbldonation_item.donationitem_itemid = tblshelter_item.itemid
      ) - (
        tblshelter_item.quantityused
      ), 0) AS currentquantity
      FROM tblshelter_item
      WHERE item_shelterid = @shelterId;
      ''',
      substitutionValues: {
        'shelterId': shelterId,
        'isin': 1,
      },
    );

    for (var row in results) {
      userVolunteering.add({
        'itemid': row[0].toString(),
        'item_name': row[1].toString(),
        'item_image': row[2] != null ? row[2] as Uint8List : null,
        'item_price': row[3],
        'isFlagged': row[4] == 1 ? 'Yes' : 'No',
        'quantityneeded': row[6],
        'quantity': row[7],
        'currentquantity': row[9],
      });
    }
    await _dbService.closeConnection();
    return userVolunteering;
  }

  Future<List<Map<String, dynamic>>> getUserPastVolunteering(String userloggedid) async {
    List<Map<String, dynamic>> userVolunteering = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();

    List results = await _dbService.connection.query(
      '''
    SELECT
      (SELECT tblshelter.shelter_name 
        FROM tblshelter 
        WHERE tblshelter.shelterid = tblShelter_Volunteer.volunteer_shelterid
      ),
      (SELECT tblshelter.shelter_image 
        FROM tblshelter 
        WHERE tblshelter.shelterid = tblShelter_Volunteer.volunteer_shelterid
      ),
      (SELECT task_name 
        FROM tblvolunteertask  
        WHERE tblvolunteertask.taskid = tblShelter_Volunteer.volunteer_taskid_applied
      ) AS TaskApplied,
      (SELECT task_name 
        FROM tblvolunteertask  
        WHERE tblvolunteertask.taskid = tblShelter_Volunteer.volunteer_taskid_get
      ) AS TaskAssigned,
      volunteer_date,
      volunteer_time,
      status
    FROM tblShelter_Volunteer
    WHERE tblShelter_Volunteer.volunteer_userid = @userloggedid
    AND status = @status
    AND volunteer_date <= NOW()
    ''',
      substitutionValues: {
        'userloggedid': userloggedid,
        'status': 1,
      },
    );

    for (var row in results) {
      userVolunteering.add({
        'shelter_name': row[0].toString(),
        'shelter_image': row[1] != null ? row[1] as Uint8List : null,
        'TaskAssigned': row[3].toString(),
        'volunteer_date': row[4].toString(),
      });
    }
    await _dbService.closeConnection();
    return userVolunteering;
  }

  Future<List<Map<String, dynamic>>> getUserDonationFromAWS(String userloggedid) async {
    List<Map<String, dynamic>> userDonation = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();

    List results = await _dbService.connection.query(
      '''
      SELECT *
        FROM (
            SELECT 
                donationId,
                (SELECT tblshelter.shelter_name 
                    FROM tblshelter 
                    WHERE tblshelter.shelterid = tblDonation.donation_shelterId
                ) AS shelter_name,
                (SELECT tblshelter.shelter_image
                    FROM tblshelter 
                    WHERE tblshelter.shelterid = tblDonation.donation_shelterId
                ) AS shelter_image,
                donation_userId,
                (
                  SELECT 
                    SUM(
                        (SELECT tblShelter_item.item_price 
                          FROM tblShelter_item 
                          WHERE tblDonation_item.donationitem_itemid = tblShelter_item.itemid
                        ) * quantity
                    )
                    FROM tblDonation_item
                    WHERE tblDonation_item.donationitem_donationid = tblDonation.donationId
                ) AS "Total_Donation",
                (SELECT TO_CHAR(tblDonation_item.inDatetime, 'HH24:MI DD-MM-YYYY')
                 FROM tblDonation_item
                 WHERE tblDonation_item.donationItem_donationId = tblDonation.donationId
                 ORDER BY tblDonation_item.inDatetime ASC LIMIT 1
                ) AS "Date"
            FROM tblDonation
            WHERE tblDonation.donation_userId = @userid
        ) AS donations
        WHERE "Total_Donation" IS NOT NULL
        ORDER BY "Date" DESC;
    ''',
      substitutionValues: {'userid': userloggedid},
    );

    for (var row in results) {
      userDonation.add({
        'shelter_name': row[1].toString(),
        'shelter_image': row[2] != null ? row[2] as Uint8List : null,
        'Total_Donation': row[4].toString(),
        'Date': row[5].toString(),
      });
    }
    await _dbService.closeConnection();
    return userDonation;
  }

  Future<List<Map<String, dynamic>>> getDonationMoreFromAWS(String latitude, String longitude) async {
    List<Map<String, dynamic>> userDonation = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();

    List results = await _dbService.connection.query(
      '''
      SELECT 
        tblshelter.shelterid,
        tblshelter.shelter_name,
        tblshelter.shelter_image,
        (6371 * acos(cos(radians(@latitude)) * cos(radians(latitude)) 
          * cos(radians(longitude) - radians(@longitude)) + sin(radians(@latitude))
          * sin(radians(latitude)))
        ) AS distance,
        (
          SELECT STRING_AGG(tblshelter_item.item_name, ', ')
          FROM tblshelter_item 
          WHERE tblshelter_item.item_shelterid = tblshelter.shelterid
          AND tblshelter_item.isflagged = 1
        ) AS all_item
      FROM tblshelter
      WHERE (
          SELECT STRING_AGG(tblshelter_item.item_name, ', ')
          FROM tblshelter_item 
          WHERE tblshelter_item.item_shelterid = tblshelter.shelterid
          AND tblshelter_item.isflagged = 1  
      ) IS NOT NULL;
    ''',
      substitutionValues: {
        'latitude': latitude,
        'longitude': longitude,
      },
    );

    for (var row in results) {
      userDonation.add({
        'shelterid': row[0].toString(),
        'shelter_name': row[1].toString(),
        'shelter_image': row[2] != null ? row[2] as Uint8List : null,
        'distance': row[3].toString(),
        'all_item': row[4].toString(),
      });
    }
    await _dbService.closeConnection();
    return userDonation;
  }

  Future<List<Map<String, dynamic>>> getPersonalInfoFromAWS(String userloggedid) async {
    List<Map<String, dynamic>> personalInfo = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();

    List results = await _dbService.connection.query(
      '''
      SELECT fname,lname,gender,email,phone,password FROM tbluser
      WHERE userid = @userid
    ''',
      substitutionValues: {
        'userid': userloggedid,
      },
    );

    for (var row in results) {
      personalInfo.add({
        'farahanim': row[0].toString(),
        'lname': row[1].toString(),
        'gender': row[2].toString(),
        'email': row[3].toString(),
        'phone': row[4].toString(),
        'password': row[5].toString(),
      });
    }
    await _dbService.closeConnection();
    return personalInfo;
  }

  Future<List<Map<String, dynamic>>> getVolunteerFromAWS(String shelterId) async {
    List<Map<String, dynamic>> volunteerList = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();

    List results = await _dbService.connection.query(
      '''
      SELECT 
        v.volunteerid,
        u.user_image,
        CONCAT(u.fname, ' ', u.lname) AS full_name,
        u.phone,
        u.email,
        (
          SELECT task_name 
          FROM tblvolunteertask t 
          WHERE t.taskid = v.volunteer_taskid_applied 
        ) AS task_name,
        TO_CHAR(v.volunteer_date, 'DD/MM/YYYY') AS volunteer_date,
        TO_CHAR(volunteer_time, 'HH12:MI AM') AS volunteer_time,
        CASE 
          WHEN v.status = 0 THEN 'Pending'
          WHEN v.status = 1 THEN 'Approved'
          WHEN v.status = 2 THEN 'Rejected'
        END AS "status",
        CASE 
          WHEN v.status = 0 THEN 'Colors.orange'
          WHEN v.status = 1 THEN 'Colors.green'
          WHEN v.status = 2 THEN 'Colors.red'
        END AS status_color
      FROM tblshelter_volunteer v
      JOIN tbluser u
      ON v.volunteer_userid = u.userid
      WHERE volunteer_date > NOW()
      AND v.volunteer_shelterid = @shelterid
    ''',
      substitutionValues: {
        'shelterid': shelterId,
      },
    );

    for (var row in results) {
      volunteerList.add({
        'volunteerId': row[0].toString(),
        'user_image': row[1] != null ? row[1] as Uint8List : null,
        'name': row[2].toString(),
        'phone': row[3].toString(),
        'email': row[4].toString(),
        'task': row[5].toString(),
        'volunteer_date': row[6].toString(),
        'volunteer_time': row[7].toString(),
        'status': row[8].toString(),
        'color': row[9].toString(),
      });
    }
    await _dbService.closeConnection();
    return volunteerList;
  }

  Future<List<Map<String, dynamic>>> getTotalDonationDonatorFromAWS(String shelterId) async {
    List<Map<String, dynamic>> totalDonationDonator = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();

    List results = await _dbService.connection.query(
      '''
      SELECT 
          SUM(donation_sum) AS "Total Donation",
          COUNT(DISTINCT d.donation_userid) AS "Total Donator"
      FROM (
          SELECT d.donationid, SUM(item.item_price * di.quantity) AS donation_sum
          FROM tbldonation d
          JOIN tbldonation_item di ON d.donationid = di.donationitem_donationid
          JOIN tblshelter_item item ON item.itemid = di.donationitem_itemid
          WHERE d.donation_shelterid = @shelterId
          GROUP BY d.donationid
      ) AS donation_totals
      JOIN tbldonation d ON donation_totals.donationid = d.donationid
      WHERE d.donation_shelterid = @shelterId
    ''',
      substitutionValues: {
        'shelterId': shelterId,
      },
    );

    for (var row in results) {
      totalDonationDonator.add({
        'totalDonation': row[0].toString(),
        'totalDonator': row[1].toDouble(),
      });
    }
    await _dbService.closeConnection();
    return totalDonationDonator;
  }

  Future<List<Map<String, dynamic>>> getDonationListFromAWS(String shelterId) async {
    List<Map<String, dynamic>> donationList = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();

    List results = await _dbService.connection.query(
      '''
      SELECT 
          d.donationid,
          STRING_AGG(
              di.quantity || ' ' || item.item_name,
              ', '
          ) AS "Donated item",
          MAX(
              CASE
                  WHEN di.isin = 0 THEN 'Not Purchased'
                  WHEN di.isin = 1 THEN 'Purchased'
              END
          ) AS "IsIn"
      FROM tbldonation d
      JOIN tbldonation_item di ON d.donationid = di.donationitem_donationid
      JOIN tblshelter_item item ON di.donationitem_itemid = item.itemid
      WHERE d.donation_shelterid  = @shelterId
      GROUP BY d.donationid;
    ''',
      substitutionValues: {
        'shelterId': shelterId,
      },
    );

    for (var row in results) {
      donationList.add({
        'donationId': row[0].toString(),
        'DonatedItem': row[1].toString(),
        'status': row[2].toString(),
      });
    }
    await _dbService.closeConnection();
    return donationList;
  }

  Future<List<Map<String, dynamic>>> getDonationDetailFromAWS(String shelterId, String donationId) async {
    List<Map<String, dynamic>> donationDetails = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();

    List results = await _dbService.connection.query(
      '''
      SELECT 
          d.donationid,
          STRING_AGG(
              u.fname || ' ' || u.lName,
              ', '
          ) AS "Full name",
          u.user_image,
          u.phone,
          u.email,
          STRING_AGG(
              di.quantity || ' ' || item.item_name,
              ', '
          ) AS "Donated item",
          SUM(
              (SELECT tblShelter_item.item_price 
               FROM tblShelter_item 
               WHERE di.donationitem_itemid = tblShelter_item.itemid
              ) * di.quantity
          ) AS "Donated money",
          MAX(
              CASE
                  WHEN di.isin = 0 THEN 'Not Purchased'
                  WHEN di.isin = 1 THEN 'Purchased'
              END
          ) AS "IsIn"
      FROM tbldonation d
      JOIN tbldonation_item di ON d.donationid = di.donationitem_donationid
      JOIN tbluser u ON d.donation_userid = u.userid
      JOIN tblshelter_item item ON di.donationitem_itemid = item.itemid
      WHERE d.donation_shelterid = @shelterId AND d.donationid = @donationId
      GROUP BY 
          d.donationid,
          u.fname,
          u.lname,
          u.user_image,
          u.phone,
          u.email;
    ''',
      substitutionValues: {
        'shelterId': shelterId,
        'donationId': donationId,
      },
    );

    for (var row in results) {
      donationDetails.add({
        'donationId': row[0].toString(),
        'fullName': row[1].toString(),
        'user_image': row[2] != null ? row[2] as Uint8List : null,
        'phone': row[3].toString(),
        'email': row[4].toString(),
        'donatedItem': row[5].toString(),
        'donatedMoney': row[6].toString(),
        'status': row[7].toString(),
      });
    }
    await _dbService.closeConnection();
    return donationDetails;
  }

  Future<List<Map<String, dynamic>>> getTaskFromAWS() async {
    List<Map<String, dynamic>> taskList = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();

    List results = await _dbService.connection.query('''
      Select * from tblvolunteertask
    ''');

    for (var row in results) {
      taskList.add({
        'taskId': row[0].toString(),
        'task_name': row[1].toString(),
      });
    }
    await _dbService.closeConnection();
    return taskList;
  }

  Future<List<Map<String, dynamic>>> getShelterDetailFromAWS(String shelterId) async {
    List<Map<String, dynamic>> shelterDetail = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();

    List results = await _dbService.connection.query(
      '''
      SELECT 
        u.user_image,
        s.shelter_name,
        u.email,
        s.ison,
        s.address,
        u.phone,
        u.password
      FROM tblshelter s
      JOIN tbluser u 
      ON s.shelter_userid = u.userid
      WHERE s.shelterid = @shelterId
       ''',
      substitutionValues: {
        'shelterId': shelterId,
      },
    );

    for (var row in results) {
      shelterDetail.add({
        'user_image': row[0] != null ? row[0] as Uint8List : null,
        'shelter_name': row[1].toString(),
        'email': row[2].toString(),
        'ison': row[3] == 1, // Convert to boolean: true if 1, false otherwise
        'address': row[4].toString(),
        'phone': row[5].toString(),
        'password': row[6].toString(),
      });
    }
    await _dbService.closeConnection();
    return shelterDetail;
  }

  Future<List<Map<String, dynamic>>> getShelterRequest() async {
    List<Map<String, dynamic>> shelterRequest = [];
    await _dbService.initializeConnection();
    await _dbService.getConnection();

    List results = await _dbService.connection.query(
      '''
        SELECT * FROM tblshelter WHERE applystatus = @applystatus
       ''',
      substitutionValues: {
        'applystatus': 0,
      },
    );

    for (var row in results) {
      shelterRequest.add({
        'shelterid': row[0].toString(),
        'shelter_name': row[1].toString(),
        'shelter_capacity': row[2].toString(),
        'address': row[3].toString(),
        'buildingNo': row[4].toString(),
        'city': row[5].toString(),
        'state': row[6].toString(),
        'latitude': row[7],
        'longitude': row[8],
        'shelter_image': row[12] != null ? row[12] as Uint8List : null,
      });
    }
    await _dbService.closeConnection();
    return shelterRequest;
  }

  Future<void> createReport(String subcategoryId, String latitude,String longitude, String severity, String userId) async {
    try {
      await _dbService.initializeConnection();
      await _dbService.connection.query(
        '''
        INSERT INTO tblreport (report_subcategoryId, latitude, longitude, report_datetime, severity,report_userId, isactive) 
        VALUES (@subcategoryId, @latitude, @longitude,NOW(), @severity, @userId, @isActive)
        ''',
        substitutionValues: {
          'subcategoryId': subcategoryId,
          'latitude': latitude,
          'longitude': longitude,
          'severity': severity,
          'userId': userId,
          'isActive': 1,
        },
      );
    } catch (e) {
      throw Exception('Failed to insert: $e');
    } finally {
      _dbService.connection.close();
    }
  }

  Future<void> createNewUser(String fname, String lname, String email, String phone, String password) async {
    try {
      await _dbService.initializeConnection();
      await _dbService.connection.query(
        '''
        INSERT INTO tbluser(fname,lname,email,phone,password,user_image,isgoogle,isverified,register_datetime)
        VALUES(@fname,@lname,@email,@phone,@password,@user_image,@isgoogle,@isverified,NOW())
        ''',
        substitutionValues: {
          'fname': fname,
          'lname': lname,
          'email': email,
          'phone': phone,
          'password': password,
          'user_image': null,
          'isgoogle': 0,
          'isverified': 1,
        },
      );
    } catch (e) {
      throw Exception('Failed to insert: $e');
    } finally {
      _dbService.connection.close();
    }
  }

  Future<void> createNewUserGoogle(String fname, String lname, String email, Uint8List? image) async {
    try {
      await _dbService.initializeConnection();
      final base64Image = image != null ? base64Encode(image) : null;
      await _dbService.connection.query(
        '''
      INSERT INTO tbluser(fname,lname,email,phone,password,user_image,isgoogle,isverified,register_datetime)
      VALUES(@fname,@lname,@email,@phone,@password,(decode(@base64Image, \'base64\')),@isgoogle,@isverified,NOW())
      ''',
        substitutionValues: {
          'fname': fname,
          'lname': lname,
          'email': email,
          'phone': null,
          'password': null,
          'base64Image': base64Image,
          'isgoogle': 0,
          'isverified': 1,
        },
      );
    } catch (e) {
      print('Database error: $e');
      throw Exception('Failed to insert: $e');
    } finally {
      await _dbService.connection.close();
    }
  }

  Future<int> insertDonationIntoAWS(String shelterid, String userId) async {
    try {
      await _dbService.initializeConnection();
      var result = await _dbService.connection.query(
        '''
        INSERT INTO tbldonation(donation_shelterid,donation_userid)
        VALUES(@shelterid,@userId) RETURNING donationid
        ''',
        substitutionValues: {
          'shelterid': shelterid,
          'userId': userId,
        },
      );
      int donationId = result.first[0];
      return donationId;
    } catch (e) {
      throw Exception('Failed to insert: $e');
    } finally {
      _dbService.connection.close();
    }
  }

  Future<void> insertShelterItem(String itemName, Uint8List bytes, String price,String isflagged, String shelterId, String qtyNeeded) async {
    try {
      await _dbService.initializeConnection();
      final base64Image = base64Encode(bytes);
      await _dbService.connection.query(
        '''
        INSERT INTO tblshelter_item(item_name,item_image,item_price,isFlagged,item_shelterid,quantityneeded,quantityused)
        VALUES(@itemName,(decode(@base64Image, \'base64\')),@price,@isflagged,@shelterId,@qtyNeeded,@used);
        ''',
        substitutionValues: {
          'itemName': itemName,
          'base64Image': base64Image,
          'price': price,
          'isflagged': isflagged,
          'shelterId': shelterId,
          'qtyNeeded': qtyNeeded,
          'used': 1,
        },
      );
    } catch (e) {
      throw Exception('Failed to insert: $e');
    } finally {
      _dbService.connection.close();
    }
  }

  Future<void> insertDonationDetailsIntoAWS(String donationId, String itemId, int quantity) async {
    try {
      await _dbService.initializeConnection();
      await _dbService.connection.query(
        '''
        INSERT INTO tbldonation_item(donationitem_donationid,donationitem_itemid,quantity,isin,indatetime)
        VALUES(@donationId,@itemId,@quantity,@isin,NOW())
        ''',
        substitutionValues: {
          'donationId': donationId,
          'itemId': itemId,
          'quantity': quantity,
          'isin': 0,
        },
      );
      print("Insertion into tbldonation_item successful");
    } catch (e) {
      throw Exception('Failed to insert into tbldonation_item: $e');
    } finally {
      _dbService.connection.close();
    }
  }

  Future<void> updateDonationDetails(String donationId) async {
    try {
      await _dbService.initializeConnection();
      await _dbService.connection.query(
        '''
        UPDATE tbldonation_item
          SET isin = 1
          WHERE tbldonation_item.donationitem_itemid IN (
              SELECT di.donationitem_itemid
              FROM tbldonation_item di
              JOIN tbldonation d ON di.donationitem_donationid = d.donationid
              WHERE d.donationid = @donationId
          );
        ''',
        substitutionValues: {
          'donationId': donationId,
        },
      );
    } catch (e) {
      throw Exception('Failed to insert: $e');
    } finally {
      _dbService.connection.close();
    }
  }

  Future<void> updateIsActive(String subcategory,double lat,double long) async {
    try {
      await _dbService.initializeConnection();
      await _dbService.connection.query(
        '''
        UPDATE tblreport
        SET isactive = 0
        WHERE report_subcategoryid = @subcategory
        AND ROUND(latitude) = ROUND(@lat)
        AND ROUND(longitude) = ROUND(@long)
        AND report_datetime = (
            SELECT MAX(report_datetime)
            FROM tblreport
            WHERE report_subcategoryid = @subcategory
            AND ROUND(latitude) = ROUND(@lat)
            AND ROUND(longitude) = ROUND(@long)
        ) AND isactive = 1;
        ''',
        substitutionValues: {
          'isactive': 0,
          'subcategory': subcategory,
          'lat': lat,
          'long': long,
        },
      );
    } catch (e) {
      throw Exception('Failed to insert: $e');
    } finally {
      _dbService.connection.close();
    }
  }

  Future<void> updateVolunteerReject(String volunteerId) async {
    try {
      await _dbService.initializeConnection();
      await _dbService.connection.query(
        '''
        UPDATE tblshelter_volunteer
        SET status = 2
        WHERE volunteerid = @volunteerId;
        ''',
        substitutionValues: {
          'volunteerId': volunteerId,
        },
      );
    } catch (e) {
      throw Exception('Failed to insert: $e');
    } finally {
      _dbService.connection.close();
    }
  }

  Future<void> updateIsFlagged(String itemId, String option) async {
    try {
      await _dbService.initializeConnection();
      await _dbService.connection.query(
        '''
        UPDATE tblshelter_item
        SET isflagged = @option
        WHERE itemid = @itemid;
        ''',
        substitutionValues: {
          'option': option,
          'itemid': itemId,
        },
      );
    } catch (e) {
      throw Exception('Failed to insert: $e');
    } finally {
      _dbService.connection.close();
    }
  }

  Future<void> updateItem(String itemId, String itemName, int neededQty, double price) async {
    try {
      await _dbService.initializeConnection();
      await _dbService.connection.query(
        '''
        UPDATE tblshelter_item
        SET item_name = @itemName,
          item_price = @price,
          quantityneeded = @neededQty
         WHERE itemid = @itemid
        ''',
        substitutionValues: {
          'itemid': itemId,
          'itemName': itemName,
          'neededQty': neededQty,
          'price': price,
        },
      );
    } catch (e) {
      throw Exception('Failed to insert: $e');
    } finally {
      _dbService.connection.close();
    }
  }

  Future<void> updateItemUsage(String itemId,int qtyUsed) async {
    try {
      await _dbService.initializeConnection();
      await _dbService.connection.query(
        '''
        UPDATE tblshelter_item
        SET quantityused = quantityused + @qtyUsed
        WHERE itemid = @itemid;
        ''',
        substitutionValues: {
          'itemid': itemId,
          'qtyUsed': qtyUsed,
        },
      );
    } catch (e) {
      throw Exception('Failed to insert: $e');
    } finally {
      _dbService.connection.close();
    }
  }

  Future<void> updateShelterStatus(String shelterId, int status) async {
    try {
      await _dbService.initializeConnection();
      await _dbService.connection.query(
        '''
        UPDATE tblshelter
        SET ison = @status
         WHERE shelterid = @shelterid
        ''',
        substitutionValues: {
          'shelterid': shelterId,
          'status': status,
        },
      );
      _dbService.connection.close();
    } catch (e) {
      throw Exception('Failed to insert: $e');
    } finally {
      _dbService.connection.close();
    }
  }

  Future<void> deleteItem(String itemId) async {
    try {
      await _dbService.initializeConnection();
      await _dbService.connection.query(
        '''
        DELETE FROM tblshelter_item
         WHERE itemid = @itemid
        ''',
        substitutionValues: {
          'itemid': itemId,
        },
      );
    } catch (e) {
      throw Exception('Failed to insert: $e');
    } finally {
      _dbService.connection.close();
    }
  }

  Future<void> updateVolunteerAccept(String volunteerId, String taskName) async {
    try {
      await _dbService.initializeConnection();
      await _dbService.connection.query(
        '''
        UPDATE tblshelter_volunteer
          SET volunteer_taskid_get = (
            Select taskid FROM tblvolunteertask
            WHERE task_name = @taskName
          ), status = 1
          WHERE volunteerid = @volunteerId;
        ''',
        substitutionValues: {
          'volunteerId': volunteerId,
          'taskName': taskName,
        },
      );
    } catch (e) {
      throw Exception('Failed to insert: $e');
    } finally {
      _dbService.connection.close();
    }
  }

  Future<void> insertUserVolunteer(String userid, String shelterid, String date, String time, String taskIdApllied) async {
    try {
      await _dbService.initializeConnection();
      await _dbService.connection.query(
        '''
        INSERT INTO tblShelter_Volunteer(
            volunteer_userId,
            volunteer_shelterId,
            volunteer_date,
            volunteer_time,
            volunteer_taskId_applied,
            datetime_applied,
            status
        ) VALUES (
            @userid,                              
            @shelterid,                            
            @date,                    
            @time,           
            @taskid,                              
            NOW(),       
            @status                            
        );
          ''',
        substitutionValues: {
          'userid': userid,
          'shelterid': shelterid,
          'date': date,
          'time': '$date $time',
          'taskid': taskIdApllied,
          'status': 0,
        },
      );
    } catch (e) {
      throw Exception('Failed to insert: $e');
    } finally {
      _dbService.connection.close();
    }
  }

  Future<void> insertNews(String newstitle, Uint8List newsImage, String description, String severity, String subcategory) async {
    try {
      await _dbService.initializeConnection();
      final base64Image = base64Encode(newsImage);
      await _dbService.connection.query(
        '''
        INSERT INTO tblnews(
            newsTitle,
            newsDate,
            news_image,
            isAnnouncement,
            description,
            severity,
            news_subcategoryid
        ) VALUES (
          @newstitle,
          NOW(),
          (decode(@base64Image, \'base64\')),
          @isannouncement,
          @description,
          @severity,
          @subcategory       
        );
          ''',
        substitutionValues: {
          'newstitle': newstitle,
          'base64Image': base64Image,
          'isannouncement': 0,
          'description': description,
          'severity': severity,
          'subcategory': subcategory,
        },
      );
    } catch (e) {
      throw Exception('Failed to insert: $e');
    } finally {
      _dbService.connection.close();
    }
  }

  Future<void> insertAnnouncement(Uint8List newsImage) async {
    try {
      await _dbService.initializeConnection();
      final base64Image = base64Encode(newsImage);
      await _dbService.connection.query(
        '''
        INSERT INTO tblnews(
            newsDate,
            news_image,
            isAnnouncement
        ) VALUES (
          NOW(),
          (decode(@base64Image, \'base64\')),
          @isannouncement 
        );
          ''',
        substitutionValues: {
          'base64Image': base64Image,
          'isannouncement': 1,
        },
      );
    } catch (e) {
      throw Exception('Failed to insert: $e');
    } finally {
      _dbService.connection.close();
    }
  }

  Future<void> shelterRequestApproval(String shelterId,int approval) async {
    try {
      await _dbService.initializeConnection();
      await _dbService.connection.query(
        '''
        UPDATE tblshelter 
        SET applystatus = @applystatus
        WHERE shelterid = @shelterid
          ''',
        substitutionValues: {
          'applystatus': approval,
          'shelterid': shelterId,
        },
      );
    } catch (e) {
      throw Exception('Failed to insert: $e');
    } finally {
      _dbService.connection.close();
    }
  }
}

class DatabaseService {
  late PostgreSQLConnection connection;

  // Constructor to initialize the connection
  Future<void> initializeConnection() async {
    await dotenv.load(fileName: ".env");
    connection = PostgreSQLConnection(
      dotenv.env['DB_HOST']!, // host
      5432, // port
      dotenv.env['DB_NAME']!, // database name
      username: dotenv.env['DB_USER']!, // username
      password: dotenv.env['DB_PASSWORD']!, // password
      useSSL: true, // SSL required for Azure PostgreSQL
    );

    // Open the connection
    await connection.open();
  }

  // Get connection method
  Future<PostgreSQLConnection> getConnection() async {
    if (connection.isClosed) {
      await initializeConnection();
    }
    return connection;
  }

  // Close the connection
  Future<void> closeConnection() async {
    if (!connection.isClosed) {
      await connection.close();
    }
  }

  Future<void> killAllConnectionsExceptCurrent() async {
    final conn = await getConnection();

    try {
      // Terminate all connections except the current one
      await conn.query('''
        WITH connections_to_terminate AS (
            SELECT pid
            FROM pg_stat_activity
            WHERE pg_stat_activity.datname = current_database()
            AND pid <> pg_backend_pid()
            ORDER BY backend_start DESC
            OFFSET 5
        )
        SELECT pg_terminate_backend(pid)
        FROM connections_to_terminate;
      ''');
      print('All other connections have been terminated except for the last 5');
    } catch (e) {
      print('Error terminating connections: $e');
      throw Exception('Failed to terminate connections.');
    }
  }
}

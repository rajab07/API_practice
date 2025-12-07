import 'package:api_practice/API2/controller2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ApiScreen2 extends StatelessWidget {
  ApiScreen2({super.key});
  var apiController2 = Get.put(ApiController2());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:Obx((){
     if(apiController2.isLoading.value)
     {
      return Center(child: CircularProgressIndicator());


     }return ListView.builder(
      itemCount: apiController2.userList.length,
      itemBuilder:(context, index){
        return Padding(padding: EdgeInsets.all(10),
        child: Container(
         
          child: Column(
            children: [
              Text("ID is :${apiController2.userList[index].id}"),
              SizedBox(height: 10,),
               Text("Slug is: ${apiController2.userList[index].slug}"),
               SizedBox(height: 10,),
                Text("Category is ${apiController2.userList[index].category}"),
                SizedBox(height: 10,),
              Container(
  height: 200,
  width: 300,
  decoration: BoxDecoration(
    image: DecorationImage(
      image: NetworkImage(apiController2.userList[index].image ?? ''),
      fit: BoxFit.cover,
    ),
  ),
),
 SizedBox(height: 10,),
                Text("Publised at is ${apiController2.userList[index].publishedAt}"),
                 SizedBox(height: 10,),
                Text("Category is ${apiController2.userList[index].status}"),
                 SizedBox(height: 10,),
                Text("thumbnail is ${apiController2.userList[index].thumbnail}"),
                 SizedBox(height: 10,),
                Text("Content is ${apiController2.userList[index].content}"),
                 SizedBox(height: 10,),
                Text("Title is ${apiController2.userList[index].title}"),
                 SizedBox(height: 10,),
                Text("URl is ${apiController2.userList[index].url}"),
                 SizedBox(height: 10,),
                Text("Updated Date is ${apiController2.userList[index].updatedAt}"),
                 SizedBox(height: 10,),


            ],
          ),
        ),
        );
      }
       );

      })
    );
  }
}

import 'package:api_practice/API3/controller3.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ApiScreen3 extends StatelessWidget {
   ApiScreen3({super.key});
   var apicontroller3=Get.put(ControllerAPI3());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx((){
        if(apicontroller3.isLoading.value){
          return Center(child: CircularProgressIndicator(),);
        }return ListView.builder(
          itemCount:apicontroller3.listApiData.length ,
          
          itemBuilder: (context,index){
            return Padding(padding: EdgeInsets.all(10),
            child: Column(
              children: [
                Text("ID API 3 is: ${apicontroller3.listApiData[index].id}"),
                 SizedBox(height: 10,),
                Text("Category is ${apicontroller3.listApiData[index].category}"),
                 SizedBox(height: 10,),
                Text("slug is ${apicontroller3.listApiData[index].slug}"),
                SizedBox(height: 10,),
                Container(
                  height: 200,
                  width: 350,
                  decoration: BoxDecoration(
                    image: DecorationImage(image: NetworkImage(apicontroller3.listApiData[index].image??''))
                  ),
                ),
                 SizedBox(height: 10,),
                Text("Publish Date is ${apicontroller3.listApiData[index].publishedAt}"),
                 SizedBox(height: 10,),
                Text("Status is ${apicontroller3.listApiData[index].status}"),
                 SizedBox(height: 10,),
                Text("Title is ${apicontroller3.listApiData[index].title}"),
                 SizedBox(height: 10,),
                Text(" ${apicontroller3.listApiData[index].content}"),
              ],
            ),
            
            );
          }
          
          );


      }),
    );
  }
}
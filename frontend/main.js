async function countVisit(){
  try{
    const response = await fetch("https://0b56m4gxm9.execute-api.us-east-2.amazonaws.com/count");
    
    if (!response.ok){
      throw new Error("API error:" + response.status);
    }

    const data = await response.json();

		const count = document.getElementById("visit-count");
    const visits = document.getElementById("visits");
		count.textContent = data.count;     
    visits.hidden = false;
  }
  catch (error){
    console.log("Failed to count visit: ", error);
  }

}

countVisit();

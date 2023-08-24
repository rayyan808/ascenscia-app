import * as functions from 'firebase-functions';
import axios from 'axios';
// // Start writing Firebase Functions
// // https://firebase.google.com/docs/functions/typescript
//
export const login = functions.https.onRequest((request, response) => {
    functions.logger.info("login to provider", { structuredData: true });
    axios
        .post("https://sandbox.elabjournal.com/api/v1/auth/user", { "username": "dev@ascenscialabs.com", "password": ":7LSHoA4" })
        .then(userResponse => {
            console.log(userResponse.data);
            return response.json(userResponse.data);
        })
        .catch(error => {
            console.log(error);
            response.send(error);
        });
});

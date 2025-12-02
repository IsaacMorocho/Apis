# Laboratorio 
# Consumo de API's con flutter

El presente repositorio tiene la funcionalidad de consumir la API "PokeAPI" para mostrar las caracteristicas de un pokemon que el usuario decida buscar en la barra de busqueda, y tambien la funcionalidad de consumir la api de DOGS, que muestra diferentes imagenes de perros mediante un boton que hace la solicitud GET cada vez que se acciona dicho boton.

## API: Dogs

En main() llama a runApp(MyApp()), inicializando MaterialApp con tema y colores.

Y la navegacion entre tabs esta definida por MainNavigation que gestiona dos páginas que son: **“Pokémon”** y **“Perros”**.

Al iniciar: initState() llama fetchRandomDog() para traer una imagen aleatoria de la api y hace GET a https://dog.ceo/api/breeds/image/random.

Y mostramos la imagen en una Card para luego accionar el botón “Ver otro Perro” que vuelve a llamar a la API.

<img width="251" height="664" alt="image" src="https://github.com/user-attachments/assets/fca9043c-b4b8-4215-97ff-f7a7cfc7fa19" />

## API: PokeAPI

El metodo GET se los hace a la url: **https://pokeapi.co/api/v2/pokemon/{nombre}** con el nombre en minúsculas y con trim.

Los tipos de respuestas:
- 200: guarda el JSON en _pokemon y deja de cargar.

- 404: muestra “Pokémon no encontrado”.

Luego mostramos la la informacion con el **nombre** + su **ID**, sus habilidades se muestran como una lista, sus estadisticas como una linea de progreso y sus primero 10 movimientos.

<img width="250" height="671" alt="image" src="https://github.com/user-attachments/assets/4fa93eaa-048d-4f76-b98c-3bf055ad65c2" />

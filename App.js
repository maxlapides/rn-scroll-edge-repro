import React, {useState} from 'react';
import {Button, ScrollView, Text, View} from 'react-native';
import {NavigationContainer} from '@react-navigation/native';
import {createNativeStackNavigator} from '@react-navigation/native-stack';

const Stack = createNativeStackNavigator();

function A({navigation}) {
  const [showRow, setShowRow] = useState(false);
  return (
    <View style={{flex: 1, backgroundColor: 'white', paddingTop: 24}}>
      {showRow ? (
        <>
          <View style={{height: 64}}>
            <ScrollView horizontal>
              <View testID="row" style={{flexDirection: 'row', gap: 8}}>
                {Array.from({length: 12}, (_, i) => (
                  <Text
                    key={i}
                    style={{
                      fontSize: 22,
                      color: 'white',
                      backgroundColor: '#1640aa',
                      padding: 8,
                    }}
                  >
                    Chip {i + 1}
                  </Text>
                ))}
              </View>
            </ScrollView>
          </View>
          <Button title="Unmount row" onPress={() => setShowRow(false)} />
        </>
      ) : (
        <>
          <Button
            title="Push B (marked)"
            onPress={() => navigation.push('B', {marked: true})}
          />
          <Button
            title="Push B (defaults)"
            onPress={() => navigation.push('B', {marked: false})}
          />
          <Button title="Mount row" onPress={() => setShowRow(true)} />
        </>
      )}
    </View>
  );
}

function B() {
  return (
    <ScrollView
      contentInsetAdjustmentBehavior="automatic"
      style={{backgroundColor: 'white'}}
    >
      <View testID="list" style={{height: 2400, padding: 24}}>
        <Text style={{color: 'black'}}>
          Wait for the native readout, then go back.
        </Text>
      </View>
    </ScrollView>
  );
}

export default function App() {
  return (
    <NavigationContainer>
      <Stack.Navigator>
        <Stack.Screen name="A" component={A} />
        <Stack.Screen
          name="B"
          component={B}
          options={({route}) =>
            route.params.marked
              ? {scrollEdgeEffects: {top: 'hard', bottom: 'hidden'}}
              : {}
          }
        />
      </Stack.Navigator>
    </NavigationContainer>
  );
}
